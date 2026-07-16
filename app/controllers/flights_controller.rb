# frozen_string_literal: true

class FlightsController < ApplicationController
  include SafeTimestampParser

  before_action :authenticate_user!

  def index
    flights = current_user.flights
    flights = apply_date_filter(flights)
    @flights = flights.order(departure_time: :desc).page(params[:page]).per(25)

    @start_at = start_at_param
    @end_at = end_at_param
  end

  private

  def apply_date_filter(flights)
    return flights if start_at_param.blank? && end_at_param.blank?

    range_start = start_at_param || Time.zone.at(0)
    range_end = end_at_param || Time.zone.now
    flights.where(departure_time: range_start..range_end)
  end

  def start_at_param
    return if params[:start_at].blank?

    @start_at_param ||= Time.zone.at(safe_timestamp(params[:start_at]))
  end

  def end_at_param
    return if params[:end_at].blank?

    @end_at_param ||= Time.zone.at(safe_timestamp(params[:end_at]))
  end
end
