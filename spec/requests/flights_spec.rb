# frozen_string_literal: true

require 'rails_helper'

RSpec.describe '/flights', type: :request do
  describe 'GET /index' do
    context 'when user is not logged in' do
      it 'redirects to login page' do
        get flights_url
        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when user is logged in' do
      let(:user) { create(:user) }

      before { sign_in user }

      it 'renders a successful response' do
        get flights_url
        expect(response).to be_successful
      end

      it 'lists only the current user flights' do
        create(:flight, user: user, from_code: 'EDDB', to_code: 'LFPG')
        other_user = create(:user)
        create(:flight, user: other_user, from_code: 'KJFK', to_code: 'EGLL')

        get flights_url

        expect(response.body).to include('EDDB')
        expect(response.body).to include('LFPG')
        expect(response.body).not_to include('KJFK')
        expect(response.body).not_to include('EGLL')
      end

      it 'filters flights by departure_time date window' do
        create(:flight, user: user, from_code: 'EDDB', to_code: 'LFPG',
                        departure_time: Time.zone.parse('2026-04-20 10:00'))
        create(:flight, user: user, from_code: 'LFPG', to_code: 'KJFK',
                        departure_time: Time.zone.parse('2026-06-01 10:00'))

        get flights_url, params: {
          start_at: '2026-04-01T00:00',
          end_at: '2026-04-30T23:59'
        }

        expect(response).to be_successful
        expect(response.body).to include('EDDB')
        expect(response.body).to include('LFPG')
        expect(response.body).not_to include('KJFK')
      end
    end
  end
end
