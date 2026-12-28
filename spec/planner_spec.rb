require 'spec_helper'

describe Planner do
  it 'parses the example flight plan' do

    loader = ParserLoader.new(__dir__ + '/test_xp_data_20170129')
    points_arr = loader.load_cache
    # apt.dat is not checked in, so the airports have to be supplied
    points_arr << APT.new(68.781751845, 32.752029995, 'ULMM', 'Murmansk')
    points_arr << APT.new(78.24622447, 15.46383676, 'ENSB', 'Svalbard Longyear')
    db = NavDB.new(points_arr)

    waypoint_names = %w( ULMM RD PELOR KELEK ADEXU ENEXI ATA BETMA UVSAS EDIKI OTVIK AMPIS LON ENSB )
    
    legs = Planner.wyaypoint_list_to_legs(db, waypoint_names)
    
    expect(legs.length).to eq(13)
    
    legs.each do | leg |
      expect(leg.dist_km).to be < 1000
      expect(leg.dist_km).to be > 1
    end
    
    total_distance = legs.map(&:dist_km).inject(&:+)
    expect(total_distance).to be_within(10).of(1505)

    expect(legs.first.from.ident).to eq('ULMM')
    expect(legs.last.to.ident).to eq('ENSB')
  end
  
  def fix(ident, lat, lon)
    FIX.new(lat, lon, ident, ident)
  end

  it 'maps out a transpolar route' do
    db = NavDB.new([fix('NEAR', 80.0, 30.0), fix('FAR', 80.0, -150.0)])
    leg, = Planner.wyaypoint_list_to_legs(db, %w( NEAR FAR ))

    expect(leg.dist_rads).to be_within(0.0001).of(Haversine.rpd(20))
    expect(Haversine.normalize_lon(leg.outbound_tk)).to be_within(0.001).of(0)
    expect(leg.inbound_tk).to be_within(0.001).of(180)
  end

  it 'maps out a trans-equatorial route' do
    db = NavDB.new([fix('NORTH', 10.0, 20.0), fix('SOUTH', -10.0, 20.0)])
    leg, = Planner.wyaypoint_list_to_legs(db, %w( NORTH SOUTH ))

    expect(leg.dist_rads).to be_within(0.0001).of(Haversine.rpd(20))
    expect(leg.outbound_tk).to be_within(0.001).of(180)
    expect(leg.inbound_tk).to be_within(0.001).of(180)
  end

  it 'maps out a route across the international dateline' do
    # The decoy is numerically closer to 179, but is on the other side of the globe
    db = NavDB.new([fix('WEST', 0.0, 179.0), fix('EAST', 0.0, 0.0), fix('EAST', 0.0, -179.0)])
    leg, = Planner.wyaypoint_list_to_legs(db, %w( WEST EAST ))

    expect(leg.to.lon).to eq(-179.0)
    expect(leg.dist_rads).to be_within(0.0001).of(Haversine.rpd(2))
    expect(leg.outbound_tk).to be_within(0.001).of(90)
  end

  it 'picks the closest of the points sharing an identifier' do
    db = NavDB.new([fix('AAA', 10.0, 10.0), fix('BBB', -50.0, 100.0), fix('BBB', 11.0, 10.0)])
    leg, = Planner.wyaypoint_list_to_legs(db, %w( AAA BBB ))

    expect(leg.to.lat).to eq(11.0)
  end

  it 'raises on unknown waypoints' do
    db = NavDB.new([fix('AAA', 10.0, 10.0)])

    expect { Planner.wyaypoint_list_to_legs(db, %w( AAA NOPE )) }.to raise_error(Planner::UnknownWaypoint, /NOPE/)
    expect { Planner.wyaypoint_list_to_legs(db, %w( NOPE AAA )) }.to raise_error(Planner::UnknownWaypoint, /NOPE/)
  end

  it 'replaces waypoints from a .fms file with known points less than 1 km away' do
    known = fix('AAA', 10.0, 10.0)
    db = NavDB.new([known, fix('BBB', 50.0, 50.0)])
    nearby = XPFMSParser::Waypoint.new('AAA', 31000.0, 10.001, 10.001)
    namesake = XPFMSParser::Waypoint.new('BBB', 31000.0, 11.0, 11.0)

    leg, = Planner.wyaypoints_to_legs(db, [nearby, namesake])
    expect(leg.from).to equal(known)
    expect(leg.to).to equal(namesake)
  end
end
