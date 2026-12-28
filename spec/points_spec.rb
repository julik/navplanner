require 'spec_helper'

describe 'navigation points' do
  let(:fix) { FIX.new(68.616667, 31.78, 'PELOR', 'PELOR') }
  let(:ndb) { NDB.new(78.249733, 15.401211, 'LON', 'LONGYEAR', 1000.0, 350, 25.0) }
  let(:vor) { VOR.new(69.977581, 23.371817, 'ATA', 'ALTA', 1000.0, 11740, 100.0) }
  let(:dme) { DME.new(69.977581, 23.371817, 'ATA', 'ALTA', 1000.0, 11740, 0.0) }
  let(:rsbn) { RSBN.new(69.105, 32.4267, 'VA', 'MURMANSK Kilpyavr', '25', 93.0) }

  it 'only treats beacons as radio aids' do
    expect([ndb, vor, dme, rsbn]).to all(be_radio)
    expect(fix).not_to be_radio
    expect(APT.new(0.0, 0.0, 'ULMM', 'Murmansk')).not_to be_radio
  end

  it 'converts elevations to kilometers' do
    expect([ndb, vor, dme].map(&:elev_km)).to all(be_within(0.00001).of(0.3048))
    expect(rsbn.elev_km).to be_within(0.00001).of(0.093)
    expect(fix.elev_km).to eq(10.0)
  end

  it 'computes the magnetic variation' do
    expect(fix.magnetic_variation).to be_within(0.1).of(15.7)
    expect(APT.new(-54.9, -68.3, 'SAWH', 'Ushuaia').magnetic_variation).to be_within(0.5).of(12.29)
  end

  it 'describes beacons with frequency or channel, ident and Morse code' do
    expect(ndb.to_s).to eq("NDB 350 (LON •−•• −−− −•)\nLONGYEAR")
    expect(vor.to_s).to eq("VOR 11740 (ATA •− − •−)\nALTA")
    expect(dme.to_s).to eq("DME 11740 (ATA •− − •−)\nALTA")
    expect(rsbn.to_s).to eq("25 (VA •••− •−)\nMURMANSK Kilpyavr")
  end
end
