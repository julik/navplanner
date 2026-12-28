require 'spec_helper'
require 'rack/test'
require 'cgi/escape'

describe NavplannerWeb do
  include Rack::Test::Methods

  let(:app) { NavplannerWeb }

  # Sinatra re-raises in tests instead of running the error handler
  before { NavplannerWeb.set :raise_errors, false }

  def upload(example)
    path = File.join(__dir__, 'xpfms_flightplan_examples', example)
    post '/', file: Rack::Test::UploadedFile.new(path)
  end

  def unescaped_body
    CGI.unescapeHTML(last_response.body)
  end

  it 'renders the form inside of the layout' do
    get '/'

    expect(last_response).to be_ok
    expect(last_response.body).to include('<title>NVU PLANNER</title>')
    expect(last_response.body).to match(/<form[^>]+multipart\/form-data/)
    expect(last_response.body).to include('Compute plan')
    expect(last_response.body).to match(/<input[^>]*checked/)
  end

  it 'renders in Russian' do
    get '/', lang: 'ru'

    expect(last_response).to be_ok
    expect(last_response.body).to include('Рассчитать план')
  end

  it 'computes all the plans from a list of waypoints' do
    post '/', waypoints: " rd pelor\nKELEK ", reduce_abeams: 'on'

    expect(last_response).to be_ok
    expect(unescaped_body).to include('Plan RD > KELEK (97 NM)')
    expect(unescaped_body).to include('NVU waypoint list')
    expect(unescaped_body).to include('NAS-1 legs')
    expect(unescaped_body).to include("2 RD 0 68.743333 32.818333\n11 PELOR 0 68.616667 31.780000\n11 KELEK")
    expect(unescaped_body).to include('RD PELOR KELEK</textarea>')
  end

  it 'only reduces legs when asked to, and remembers the choice' do
    waypoints = 'EDIKI OTVIK AMPIS'

    post '/', waypoints: waypoints, reduce_abeams: 'on'
    expect(last_response.body).to include('EDIKI AMPIS')
    expect(last_response.body).to match(/<input[^>]*checked/)

    post '/', waypoints: waypoints
    expect(last_response.body).not_to include('EDIKI AMPIS')
    expect(last_response.body).not_to match(/<input[^>]*checked/)
  end

  it 'computes plans from uploaded .fms files' do
    upload('UUDDUNKL01.fms')
    expect(last_response).to be_ok
    expect(unescaped_body).to include('Plan UUDD > UNKL')

    upload('UUDDUHMA01_XP10.fms')
    expect(last_response).to be_ok
    expect(unescaped_body).to include('Plan UUDD > UHMA')
  end

  it 'reports the error to Sentry and shows it' do
    expect(Sentry).to receive(:capture_exception).with(Planner::UnknownWaypoint)

    post '/', waypoints: 'RD <b>NOPE</b>'

    expect(last_response.status).to eq(500)
    expect(last_response.body).to include('Oops!')
    expect(last_response.body).to include('Unknown waypoint &lt;B&gt;NOPE')
  end

  it 'requires at least 2 waypoints' do
    post '/', waypoints: 'RD'

    expect(last_response.status).to eq(500)
    expect(last_response.body).to include('Need at least 2 waypoints')
  end
end
