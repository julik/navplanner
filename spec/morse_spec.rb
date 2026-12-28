require 'spec_helper'

describe Morse do
  it 'encodes identifiers using typographic dots and dashes' do
    expect(Morse.code('LON')).to eq('•−•• −−− −•')
  end

  it 'is case-insensitive and supports digits' do
    expect(Morse.code('a1')).to eq('•− •−−−−')
  end

  it 'refuses characters which have no code' do
    expect { Morse.code('Ж') }.to raise_error(KeyError)
  end
end
