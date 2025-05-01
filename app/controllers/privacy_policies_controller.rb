class PrivacyPoliciesController < ApplicationController
  def index
    @privacy_policies = PrivacyPolicy.order(created_at: :desc)
  end

  def show
    @privacy_policy = PrivacyPolicy.find(params[:id])
  end
end
