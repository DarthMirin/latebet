class EventsController < ApplicationController
  before_action :require_admin, except: [ :index, :show ]
  before_action :set_event, only: [ :show, :edit, :update, :destroy ]

  def index
    @events = Event.all.order(event_date: :asc, event_time: :asc)
  end

  def show
  end

  def new
    @event = Event.new
  end

  def create
    @event = Event.new(event_params)
    if @event.save
      redirect_to event_path(@event), notice: "Событие успешно создано."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @event.update(event_params)
      redirect_to events_path, notice: "Событие обновлено."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @event.destroy
    redirect_to events_path, notice: "Событие удалено."
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def event_params
    params.require(:event).permit(:country, :city, :sport_type, :teams_or_athletes, :event_date, :event_time, :time_zone, :description, :narrator_id)
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path, alert: "Доступ запрещен."
    end
  end
end
