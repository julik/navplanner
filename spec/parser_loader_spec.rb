require 'spec_helper'

describe ParserLoader do
  before :each do
    Dir.glob('./**/*.marshal').each do |p|
      File.unlink(p)
    end
  end
  
  it 'parses a complete nav data set as offered by X-Plane.com' do
    loader = ParserLoader.new(__dir__ + '/test_xp_data_20170129')
    points_arr = loader.load_cache
    expect(points_arr.length).to be > 140_000
    db = NavDB.new(points_arr)
    murmansk_ndb = db['RD'].find{|e| e.to_s =~ /murm/i }
    
    expect(murmansk_ndb).to be_kind_of(NDB)
    expect(murmansk_ndb.lat).to be_within(0.05).of(68.743333)
    expect(murmansk_ndb.lon).to be_within(0.05).of(32.818333)
    expect(murmansk_ndb.freq_int).to eq(635)
  end

  it 'parses airports, using the average of the runway ends as location' do
    apt_dat = <<~APT
      I
      1000 Version

      1 10 0 0 AAAA First Airport
      100 30.48 1 0 0.25 0 2 0 12 10.0 20.0 0 69 2 0 0 1 30 12.0 22.0 0 71 2 0 0 1
      1 10 0 0 NORW No Runways
      1 10 0 0 BBBB Last Airport
      100 30.48 1 0 0.25 0 2 0 12 -30.0 -40.0 0 69 2 0 0 1 30 -32.0 -42.0 0 71 2 0 0 1
      99
    APT

    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'apt.dat'), apt_dat)
      points = []
      ParserLoader.new(dir, Logger.new(nil)).parse_airports(points)

      expect(points).to eq([
        APT.new(11.0, 21.0, 'AAAA', 'First Airport'),
        APT.new(-31.0, -41.0, 'BBBB', 'Last Airport'),
      ])
    end
  end

  it 'parses the bundled RSBN beacons' do
    points = []
    ParserLoader.new(__dir__, Logger.new(nil)).parse_rsbn(points)

    expect(points.length).to eq(211)
    expect(points.first).to eq(RSBN.new(57.785, 28.4067, 'NP', 'PSKOV', '37', 47.0))
  end
end
