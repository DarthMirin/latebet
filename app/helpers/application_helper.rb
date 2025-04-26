module ApplicationHelper
  include SubscriptionHelper

  def sort_link(column, title = nil)
    title ||= column.titleize
    direction = column == params[:sort] && params[:direction] == "asc" ? "desc" : "asc"
    link_to title, users_logs_path(sort: column, direction: direction, period: params[:period], event_only: params[:event_only]), class: "text-decoration-none"
  end

  def format_subscription_status(user)
    return "None" unless user.subscription_active?

    time_left = (user.subscription_end_date - Time.zone.now).to_i / 1.day
    if time_left > 365
      "More than a year"
    elsif time_left > 90
      "More than 3 months"
    elsif time_left > 30
      "More than a month"
    elsif time_left > 0
      "#{time_left} day#{'s' if time_left != 1}"
    else
      hours_left = (user.subscription_end_date - Time.zone.now).to_i / 1.hour
      "#{hours_left} hour#{'s' if hours_left != 1}"
    end
  end
end
