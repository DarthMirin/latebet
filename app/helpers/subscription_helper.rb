module SubscriptionHelper
  def format_remaining_subscription_time(user)
    time = user.remaining_subscription_time
    if time[:hours] > 0
      "#{time[:hours]} ч #{time[:minutes]} min"
    elsif time[:minutes] > 0
      "#{time[:minutes]} min"
    else
      "Subscription expired. Contact the administrator to renew your subscription."
    end
  end
end
