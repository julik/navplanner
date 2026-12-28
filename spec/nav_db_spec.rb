require 'spec_helper'

describe NavDB do
  let(:fix) { FIX.new(68.0, 31.0, 'RD', 'RD') }
  let(:ndb) { NDB.new(68.74, 32.81, 'RD', 'MURMANSK NDB', 0.0, 635, 80.0) }
  let(:db) { NavDB.new([fix, ndb]) }

  it 'returns all the points sharing an identifier' do
    expect(db['RD']).to eq([fix, ndb])
    expect(db).to be_known('RD')
  end

  it 'returns an empty array for an unknown identifier' do
    expect(db['NOPE']).to eq([])
    expect(db).not_to be_known('NOPE')
  end

  it 'returns points of a class' do
    expect(db.of_class(NDB)).to eq([ndb])
    expect { db.of_class(VOR) }.to raise_error(KeyError)
  end

  it 'refuses points without an identifier' do
    expect { NavDB.new([FIX.new(1.0, 1.0, nil, nil)]) }.to raise_error(/nil identifier/)
  end
end
