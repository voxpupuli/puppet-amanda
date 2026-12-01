# frozen_string_literal: true

require 'spec_helper'

describe 'amanda' do
  context 'with multiple configurations' do
    let(:pre_condition) do
      <<~PUPPET
        amanda::config { ['daily', 'weekly']:
          configs_directory     => '/etc/amanda',
          manage_configs_source => false,
          manage_dle            => true,
        }

        amanda::disklist::dle { '/home':
          configs  => ['daily'],
          dumptype => 'standard',
        }

        amanda::disklist::dle { '/var':
          configs  => ['weekly'],
          dumptype => 'standard',
        }
      PUPPET
    end

    let(:previous_storeconfigs) { Puppet[:storeconfigs] }

    before do
      previous_storeconfigs
      Puppet[:storeconfigs] = true
      allow(Puppet::Resource.indirection).to receive(:search).and_return([])
    end

    after { Puppet[:storeconfigs] = previous_storeconfigs }

    supported_os = [{ 'operatingsystem' => 'RedHat', 'operatingsystemrelease' => ['8'] }]
    on_supported_os(supported_os: supported_os).each do |os, os_facts|
      context "on #{os}" do
        let(:facts) { os_facts }

        it 'adds each DLE fragment to its matching configuration disklist' do
          fqdn = os_facts['networking']['fqdn']
          home_fragment = contain_concat__fragment("amanda::disklist/#{fqdn}//home@daily")
          var_fragment = contain_concat__fragment("amanda::disklist/#{fqdn}//var@weekly")

          expect(exported_resources).to home_fragment.with(target: '/etc/amanda/daily/disklist')
          expect(exported_resources).to var_fragment.with(target: '/etc/amanda/weekly/disklist')
        end
      end
    end
  end
end
