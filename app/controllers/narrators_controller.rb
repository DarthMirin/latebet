class NarratorsController < ApplicationController
  before_action :require_admin
  before_action :set_narrator, only: [ :edit, :update, :destroy ]

  def index
    @narrators = Narrator.all.order(:name)
  end

  def new
    @narrator = Narrator.new
  end

  def create
    @narrator = Narrator.new(narrator_params)
    if @narrator.save
      redirect_to edit_narrator_path(@narrator), notice: "Рассказчик успешно создан."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @narrator.update(narrator_params)
      redirect_to narrators_path, notice: "Narrator updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @narrator.destroy
    redirect_to narrators_path, notice: "Narrator deleted successfully."
  end

  private

  def set_narrator
    @narrator = Narrator.find(params[:id])
  end

  def narrator_params
    params.require(:narrator).permit(:name, :discord_channel_id, :discord_bot_token, :websocket_port)
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path, alert: "You are not authorized."
    end
  end
end
