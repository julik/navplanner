require 'spec_helper'

describe XPFMSPrinter do
  def print_route(*points)
    legs = points.each_cons(2).map {|from, to| Leg.new(from, to) }
    StringIO.new.tap {|out| XPFMSPrinter.print_plan(legs, out) }.string
  end

  let(:route) {
    [
      APT.new(68.781752, 32.75203, 'ULMM', 'Murmansk'),
      NDB.new(68.743333, 32.818333, 'RD', 'MURMANSK', 0.0, 635, 80.0),
      FIX.new(68.616667, 31.78, 'PELOR', 'PELOR'),
      VOR.new(69.977581, 23.371817, 'ATA', 'ALTA', 32.0, 11740, 100.0),
    ]
  }

  it 'prints points with their type codes, preceded by the number of legs' do
    expect(print_route(*route)).to eq(<<~FMS)
      I
      3 version
      1
      3
      1 ULMM 0 68.781752 32.752030
      2 RD 0 68.743333 32.818333
      11 PELOR 0 68.616667 31.780000
      3 ATA 0 69.977581 23.371817
    FMS
  end

  it 'prints points without a type code as coordinates instead of dropping them' do
    dme = DME.new(65.826667, 176.468056, 'DM', 'DM', 32.0, 11740, 0.0)
    uploaded = XPFMSParser::Waypoint.new('CUSTOM', 31000.0, -5.5, -7.25)

    lines = print_route(route.first, dme, uploaded).lines(chomp: true)
    expect(lines.last(2)).to eq([
      '28 +65.827_+176.468 0 65.826667 176.468056',
      '28 -05.500_-007.250 0 -5.500000 -7.250000',
    ])
  end

  it 'prints a plan which can be parsed back' do
    waypoints = XPFMSParser.parse(StringIO.new(print_route(*route)))

    expect(waypoints.map(&:ident)).to eq(%w( ULMM RD PELOR ATA ))
    expect(waypoints.map(&:lat)).to eq(route.map(&:lat))
    expect(waypoints.map(&:lon)).to eq(route.map(&:lon))
  end
end
