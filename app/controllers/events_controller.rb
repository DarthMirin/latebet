class EventsController < ApplicationController
  before_action :require_login, except: [ :index ]
  before_action :require_active_subscription, except: [ :index ]
  before_action :require_admin, only: [ :new, :create, :edit, :update, :destroy ]
  before_action :set_event, only: [ :show, :edit, :update, :destroy ]
  before_action :restrict_event_access, only: [ :show ]

  def index
    @active_only = params[:active_only] == "1"
    @events = Event.includes(:narrator)
    @events = @events.active if @active_only
    @events = @events.order(event_date: :asc)
  end

  def show
  end

  def new
    @event = Event.new
  end

  def create
    @event = Event.new(event_params)
    if @event.save
      redirect_to events_path, notice: "Event created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @event.update(event_params)
      redirect_to events_path, notice: "Event updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @event.destroy
    redirect_to events_path, notice: "Event deleted successfully."
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def event_params
    params.require(:event).permit(:teams_or_athletes, :country, :city, :sport_type, :event_date, :event_time, :time_zone, :description, :narrator_id)
  end

  def restrict_event_access
    unless current_user&.admin? || current_user&.main_admin? || (current_user&.active_subscription? && (current_user.event_id.nil? || current_user.event_id == @event.id))
      redirect_to root_path, alert: "You don't have access to this event."
    end
  end
end
