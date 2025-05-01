# class OtpMailer < ApplicationMailer
  
#     def send_otp
#         @otp = params[:otp]
#         mail(to: params[:email], subject: "Your OTP for Astro App")
#     end
      
# end

class OtpMailer < ApplicationMailer
    def send_otp
      @otp = params[:otp]
      mail(to: params[:email], subject: "Your OTP Code")
    end
end
  