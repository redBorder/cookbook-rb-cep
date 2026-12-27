# Cookbook:: rbcep
# Provider:: config

include RbCep::Helper

action :add do
  begin
    user = new_resource.user
    vault_nodes = new_resource.vault_nodes
    ips_nodes = new_resource.ips_nodes
    flow_nodes = new_resource.flow_nodes
    cep_port = new_resource.cep_port
    log_dir = new_resource.log_dir
    # The memory of the service (KB): the heap of its JVM
    memory = node.dig('redborder', 'memory_services', 'redborder-cep', 'memory').to_i
    memory = new_resource.memory if memory <= 0
    heap_mb = [memory / 1024, 512].max

    ipsync, _netsync, _ifsync, _masksync = get_sync
    # The streams of the config file: the topics of the licensed modules that have sensors. A stream
    # also reads the topics of its namespaces (<topic>_<namespace uuid>, redborder-cep 4.1.0)
    fmodules = node.dig('redborder', 'license', 'fmodules') || []
    licensed = ->(m) { fmodules.include?('all') || fmodules.include?(m) }
    streams = []
    streams.push('rb_monitor', 'rb_monitor_post') if licensed.call('monitor')
    streams << 'rb_flow_post' if licensed.call('flow')
    streams << 'rb_event_post' if licensed.call('ips') && !ips_nodes.empty?
    streams << 'rb_loc_post' if licensed.call('location') && !flow_nodes.empty?
    streams << 'rb_vault_post' if licensed.call('vault') && !vault_nodes.empty?
    streams << 'rb_iot' if licensed.call('iot')
    dimensions = {}
    Dir.glob('/var/rb-extensions/*/dimensions.yml') do |item|
      begin
        dimensions.merge!(YAML.load_file(item))
      rescue StandardError => e
        puts "Error loading #{item}: #{e.message}"
        dimensions
      end
    end

    dnf_package 'redborder-cep' do
      action :nothing
    end

    dnf_package 'redborder-cep' do
      action :upgrade
      notifies :restart, 'service[redborder-cep]', :delayed
    end

    execute 'create_group' do
      command "groupadd #{user}"
      ignore_failure true
      not_if "getent group #{user}"
    end

    execute 'create_user' do
      command "/usr/sbin/useradd -g #{user} #{user}"
      ignore_failure true
      not_if "getent passwd #{user}"
    end

    # The service runs as its user (redborder-cep 4.0.0): it reads the config files and writes the
    # state of its rules and its logs
    directory '/etc/redborder-cep' do
      owner 'root'
      group user
      mode '0750'
      action :create
    end

    directory '/var/lib/redborder-cep' do
      owner user
      group user
      mode '0750'
    end

    # The state of older versions was in /etc/redborder-cep: the service starts again its rules
    execute 'move the redborder-cep state file' do
      command 'cp -p /etc/redborder-cep/state.json /var/lib/redborder-cep/state.json && ' \
              "chown #{user}:#{user} /var/lib/redborder-cep/state.json && rm -f /etc/redborder-cep/state.json"
      only_if { ::File.exist?('/etc/redborder-cep/state.json') && !::File.exist?('/var/lib/redborder-cep/state.json') }
    end

    directory log_dir do
      owner user
      group user
      mode '0755'
    end

    # The logs that older versions (running as root) left there
    execute 'chown the redborder-cep logs' do
      command "find #{log_dir} -mindepth 1 ! -user #{user} -exec chown #{user}:#{user} {} +"
      only_if "find #{log_dir} -mindepth 1 ! -user #{user} | grep -q ."
    end

    template '/etc/sysconfig/redborder-cep' do
      source 'cep_sysconfig.erb'
      owner 'root'
      group 'root'
      mode '0644'
      variables(heap_mb: heap_mb)
      cookbook 'rbcep'
      notifies :restart, 'service[redborder-cep]', :delayed
    end

    template '/etc/redborder-cep/config.yml' do
      source 'cep_config.yml.erb'
      owner 'root'
      group user
      mode '0640'
      retries 2
      variables(cep_port: cep_port, ipsync: ipsync,
                flow_nodes: flow_nodes, vault_nodes: vault_nodes,
                ips_nodes: ips_nodes, dimensions: dimensions, streams: streams)
      cookbook 'rbcep'
      notifies :restart, 'service[redborder-cep]', :delayed
    end

    # Built-in detection rules: a rule is installed when all the streams it reads are in the
    # config file, and removed when one of them is not (redborder-cep skips a rule it cannot compile)
    directory '/etc/redborder-cep/rules.d' do
      owner 'root'
      group user
      mode '0750'
    end

    builtin_rules.each do |rule, topics|
      template "/etc/redborder-cep/rules.d/#{rule}.siddhi" do
        source "rules/#{rule}.siddhi.erb"
        owner 'root'
        group user
        mode '0640'
        cookbook 'rbcep'
        action((topics - streams).empty? ? :create : :delete)
        notifies :restart, 'service[redborder-cep]', :delayed
      end
    end

    template '/etc/redborder-cep/log4j2.xml' do
      source 'cep_log4j2.xml.erb'
      owner 'root'
      group user
      mode '0640'
      retries 2
      cookbook 'rbcep'
      notifies :restart, 'service[redborder-cep]', :delayed
    end

    service 'redborder-cep' do
      service_name 'redborder-cep'
      ignore_failure true
      supports status: true, restart: true
      action [:enable, :start]
    end

    Chef::Log.info('cookbook redborder-cep has been processed.')
  rescue => e
    Chef::Log.error(e.message)
  end
end

action :remove do
  begin
    service 'redborder-cep' do
      supports stop: true
      action :stop
    end

    file '/etc/sysconfig/redborder-cep' do
      action :delete
    end

    %w(/etc/redborder-cep /var/lib/redborder-cep).each do |path|
      directory path do
        recursive true
        action :delete
      end
    end
    # uninstall package
    dnf_package 'redborder-cep' do
      action :remove
    end

    Chef::Log.info('redborder-cep has been deleted correctly.')
  rescue => e
    Chef::Log.error(e.message)
  end
end
