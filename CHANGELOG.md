cookbook-rb-cep CHANGELOG
===============

## 2.1.5

  - Miguel Negrón
    - [2a0049e] Merge pull request #32 from redBorder/improvement/#28026_cookbook_sbom_deps
  - manegron
    - [2a2ffc2] Add the cookbook dependencies and the installed packages to the SBOM

## 2.1.4

  - Miguel Negrón
    - [04e1e9a] Merge pull request #31 from redBorder/improvement/#28023_actions_node24
  - manegron
    - [d5e8b2b] Update the pinned actions to their Node 24 versions

## 2.1.3

  - Miguel Negrón
    - [b99268c] Merge pull request #27 from redBorder/improvement/#27985_pin_ci_tools
  - manegron
    - [dc76b74] Pin the CI tools and restrict the workflow token

## 2.1.2

  - Miguel Negrón
    - [71e20bf] Merge pull request #26 from redBorder/feature/sbom
  - manegron
    - [71e20bf] Generate the SBOM and the vulnerability report of each release

## 2.1.1

  - Miguel Negrón
    - [97dcbca] Merge pull request #25 from redBorder/bugfix/port_scan_initiator_flows
  - manegron
    - [84888f0] Skip the answers in the port scan rules

## 2.1.0

  - Miguel Negrón
    - [bda7d7b] Merge pull request #24 from redBorder/feature/builtin_detection_rules
  - manegron
    - [42dbdff] Read the monitor data of the namespaces in the silent sensor rule
    - [ea3efe4] Install the built-in detection rules of redborder-cep

## 2.0.0

  - Miguel Negrón
    - [9d6cf47] Merge pull request #23 from redBorder/feature/siddhi5_engine
  - manegron
    - [80e01be] Fix the logs and the syslog sink of redborder-cep
    - [47bfc0c] Configure redborder-cep 4.0.0

## 1.0.0

  - Miguel Negrón
    - [5fa9971] Merge pull request #22 from redBorder/improvement/#27292_remove_consul
  - manegron
    - [5fa9971] Merge pull request #22 from redBorder/improvement/#27292_remove_consul
    - [654bdb3] Remove consul dependencies

## 0.1.6

  - manegron
    - [873e22f] Upload cookbook only if opscode-erchef is active

## 0.1.5

  - Miguel Negrón
    - [68ca046] Merge pull request #20 from redBorder/bugfix/#24064_check_if_manager_node_has_an_ip_before_adding_firewall_rule
  - Rafael Gomez
    - [9f79dce] Using the sycn IP address and port 8478 to register the CEP service in consul

## 0.1.4

  - jnavarrorb
    - [6200287] Remove executable permissions on non-executable files

## 0.1.3

  - nilsver
    - [55c4e64] remove flush cache

## 0.1.2

  - Pablo Pérez
    - [04f4214] Merge pull request #14 from redBorder/feature/#21708_remove_darklist
  - vimesa
    - [6f42930] Remove darklist

## 0.1.1

  - vimesa
    - [a27d5f4] Remove gem netaddr

## 0.1.0

  - Daniel Castro
    - [1053764] Add nothing action for redborder-cep
    - [a26b53d] Change CEP port and restart on update to apply changes to service

## 0.0.4

  - Miguel Negrón
    - [60d2f4c] Add pre and postun to clean the cookbook

## 0.0.3

  - Rafael Gomez
    - [4f08ad5] Bugfix/#16798 redborder-cep user does not exist

## 0.0.2

  - Miguel Negrón
    - [19f3dce] fix lint
    - [6162cfe] lint resources
    - [0c3967f] lint recipes
    - [16ae1fb] lint providers
    - [3ed807d] lint libraries
    - [8488585] lint attributes
    - [6452552] Update README.md
    - [60150dd] Update rpm.yml
    - [5fe93d2] Update metadata.rb
  - Luis Blanco
    - [3d1a115] fix curl

This file is used to list changes made in each version of the logstash cookbook.

0.0.1
-----
- [javiercrg]
  - COMMIT_REF Initial release of cookbook example

- - -
Check the [Markdown Syntax Guide](http://daringfireball.net/projects/markdown/syntax) for help with Markdown.

The [Github Flavored Markdown page](http://github.github.com/github-flavored-markdown/) describes the differences between markdown on github and standard markdown.
