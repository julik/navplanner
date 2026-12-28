require 'spec_helper'
require 'open3'
require 'rbconfig'

describe 'commandline scripts' do
  def run_script(name, *args, stdin: '')
    path = File.join(__dir__, '..', 'bin', name)
    Open3.capture3(RbConfig.ruby, path, *args, stdin_data: stdin)
  end

  it 'bin/fpl prints plans for the given waypoints' do
    out, err, status = run_script('fpl', 'RD', 'PELOR', 'KELEK')

    expect(status).to be_success, err
    expect(out).to include('Plan RD > KELEK (97 NM)', 'ЧО НВУ', 'Участки НАС-1')
  end

  it 'bin/fpl fails without enough waypoints' do
    _out, err, status = run_script('fpl', 'RD')

    expect(status).not_to be_success
    expect(err).to include('Need at least 2 waypoints')
  end

  it 'bin/fpl_from_fms prints plans for a .fms file' do
    fms = File.read(File.join(__dir__, 'xpfms_flightplan_examples', 'UUDDUNKL01.fms'))
    out, err, status = run_script('fpl_from_fms', stdin: fms)

    expect(status).to be_success, err
    expect(out).to include('Plan UUDD > UNKL', 'ЧО НВУ', 'Участки НАС-1')
  end

  it 'bin/wpts prints the resolved waypoints' do
    out, err, status = run_script('wpts', 'RD', 'PELOR')

    expect(status).to be_success, err
    expect(out.lines.length).to eq(2)
    expect(out).to include('#<struct NDB', '#<struct FIX', 'ident="PELOR"')
  end
end
