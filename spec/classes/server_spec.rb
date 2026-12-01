# frozen_string_literal: true

require 'spec_helper'

describe 'amanda::server' do
  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      it { is_expected.to compile.with_all_deps }

      %w[amanda_indexd amanda_taped amanda_tcp amanda_udp].each do |service|
        it { is_expected.to contain_xinetd__service(service) }
      end

      context 'with xinetd => false' do
        let(:params) { { xinetd: false } }

        it { is_expected.to compile.with_all_deps }
        it { is_expected.not_to contain_class('xinetd') }
      end
    end
  end
end
