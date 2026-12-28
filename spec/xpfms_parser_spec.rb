require 'spec_helper'

describe XPFMSParser do
  def parse_example(name)
    path = File.join(__dir__, 'xpfms_flightplan_examples', name)
    File.open(path, 'rb') {|f| XPFMSParser.parse(f) }
  end

  it 'parses waypoints from X-Plane FMS format v.11' do
    waypoints = parse_example('UUDDUNKL01.fms')

    expect(waypoints.length).to eq(33)
    expect(waypoints.first).to eq(XPFMSParser::Waypoint.new('UUDD', 594.0, 55.408611, 37.906389))
    expect(waypoints.last).to eq(XPFMSParser::Waypoint.new('UNKL', 3400.0, 56.173056, 92.493333))
  end

  it 'parses waypoints from X-Plane FMS format v.10' do
    waypoints = parse_example('UUDDUHMA01_XP10.fms')

    expect(waypoints.length).to eq(42)
    expect(waypoints.first).to eq(XPFMSParser::Waypoint.new('UUDD', 594.0, 55.408611, 37.906389))
    expect(waypoints.last).to eq(XPFMSParser::Waypoint.new('UHMA', 194.0, 64.735, 177.738333))
    expect(waypoints.map(&:ident)).not_to include('----')
  end

  it 'returns nil for something that is not a flight plan' do
    expect(XPFMSParser.parse(StringIO.new("Hello\nthere\n"))).to be_nil
  end

  describe XPFMSParser::Waypoint do
    let(:waypoint) { XPFMSParser::Waypoint.new('PELOR', 31000.0, 68.616667, 31.78) }

    it 'can be used in place of a navigation point' do
      expect(waypoint.elev_km).to be_within(0.0001).of(9.4488)
      expect(waypoint.magnetic_variation).to be_within(0.1).of(15.7)
      expect(waypoint).not_to be_radio
      expect(waypoint.to_s).to eq('PELOR')
    end

    it 'outputs itself as Ruby code' do
      expect(eval(waypoint.to_ruby)).to eq(waypoint)
    end
  end
end
