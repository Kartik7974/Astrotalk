# module Api
#     module V1
#       module Auth
#         class RegistrationsController < Api::V1::BaseController
#             skip_before_action :verify_authenticity_token
#           def start_registration
#             data = params.permit(:name, :email, :gender, :dob, :birth_time, :city)
  
#             if User.exists?(email: data[:email])
#               render json: { error: 'Email already exists' }, status: :unprocessable_entity and return
#             end
  
#             key = "user:#{data[:email]}"
#             $redis.set(key, data.to_json, ex: 10.minutes)
  
#             render json: { message: 'User data saved temporarily', key: key }
#           end
  
#           def send_otp
#             phone = params[:phone_number]
#             key = params[:key]
  
#             if $redis.get(key).blank?
#               render json: { error: 'Session expired or invalid' }, status: :unprocessable_entity and return
#             end
  
#             otp = rand(100000..999999).to_s
#             $redis.set("otp:#{phone}", otp, ex: 5.minutes)
  
#             OtpMailer.with(email: JSON.parse($redis.get(key))["email"], otp: otp).send_otp.deliver_later
  
#             render json: { message: 'OTP sent to email' }
#           end
  
#           def verify_otp
#             phone = params[:phone_number]
#             entered_otp = params[:otp]
#             key = params[:key]
  
#             saved_otp = $redis.get("otp:#{phone}")
  
#             if saved_otp != entered_otp
#               render json: { error: 'Invalid OTP' }, status: :unauthorized and return
#             end
  
#             data = JSON.parse($redis.get(key))
#             data["phone_number"] = phone
  
#             user = User.create!(data)
  

#             $redis.del(key)
#             $redis.del("otp:#{phone}")
  
#             render json: { message: 'User created successfully', user: user }
#           end
#         end
#       end
#     end
# end
  

module BxBlockAccount
      class RegistrationsController < BxBlockAccount::BaseController
        skip_before_action :verify_authenticity_token

        # Step 1: Start registration - store data temporarily in Redis
        def start_registration
          data = params.permit(:name, :email, :gender, :dob, :birth_time, :city)

          # Check only if user is already created in DB
          if User.exists?(email: data[:email])
            render json: { error: 'Email already registered' }, status: :unprocessable_entity and return
          end

          redis_key = "user:#{data[:email]}"
          $redis.set(redis_key, data.to_json, ex: 10.minutes)

          render json: { message: 'User data saved temporarily, please enter phone number' }
        end

        # def send_otp
        #   phone = params[:phone_number]
        #   email = params[:email]
        
        #   redis_key = "user:#{email}"
        #   user_data_json = $redis.get(redis_key)
        
        #   # 🔁 If Redis session missing, fetch from DB (user already exists)
        #   if user_data_json.blank?
        #     user = User.find_by(email: email)
        #     if user.nil?
        #       render json: { error: 'Session expired or invalid' }, status: :unprocessable_entity and return
        #     end
        #     user_data = user.attributes.slice("name", "email", "gender", "dob", "birth_time", "city")
        #   else
        #     user_data = JSON.parse(user_data_json)
        #   end
        
        #   otp = rand(100000..999999).to_s
        #   $redis.set("otp:#{phone}", otp, ex: 5.minutes)
        
        #   OtpMailer.with(email: user_data["email"], otp: otp).send_otp.deliver_later
        
        #   render json: { message: 'OTP sent to email', otp: otp } # Remove in production
        # end

        def send_otp
          phone = params[:phone_number]
          email = params[:email]
        
          if phone.blank? || email.blank?
            render json: { error: 'Email and phone number are required' }, status: :unprocessable_entity and return
          end
        
          redis_key = "user:#{email}"
          user_data_json = $redis.get(redis_key)
        
          if user_data_json.blank?
            user = User.find_by(email: email)
            if user.nil?
              render json: { error: 'Session expired or invalid' }, status: :unprocessable_entity and return
            end
            user_data = user.attributes.slice("name", "email", "gender", "dob", "birth_time", "city")
          else
            user_data = JSON.parse(user_data_json)
          end
        
          user_data["phone_number"] = phone
        
          otp = rand(100000..999999).to_s
          token = SecureRandom.hex(10)
        
          # Save data in Redis using token
          $redis.set("otp_session:#{token}", user_data.to_json, ex: 10.minutes)
          $redis.set("otp_code:#{token}", otp, ex: 5.minutes)
        
          OtpMailer.with(email: email, otp: otp).send_otp.deliver_later
        
          render json: {
            message: 'OTP sent to email',
            token: token,
            otp: otp # ❗️Remove this in production
          }
        end

        # def send_otp
        #   email = params[:email]
        #   phone = params[:phone_number]
        
        #   if email.blank? && phone.blank?
        #     render json: { error: 'Email or Phone number required' }, status: :unprocessable_entity and return
        #   end
        
        #   # Find Redis key based on email or phone
        #   user_data = nil
        #   redis_key = nil
        
        #   if email.present?
        #     redis_key = "user:#{email}"
        #     user_data_json = $redis.get(redis_key)
        
        #     if user_data_json.blank?
        #       user = User.find_by(email: email)
        #       if user.nil?
        #         render json: { error: 'Session expired or invalid' }, status: :unprocessable_entity and return
        #       end
        #       user_data = user.attributes.slice("name", "email", "gender", "dob", "birth_time", "city")
        #     else
        #       user_data = JSON.parse(user_data_json)
        #     end
        #   else # phone is present
        #     otp_key = $redis.keys("otp:*").find { |k| k.include?(phone) }
        #     email_from_redis = nil
        
        #     # Try finding email from existing Redis entries (if possible)
        #     $redis.keys("user:*").each do |key|
        #       json = JSON.parse($redis.get(key) || "{}")
        #       if json["phone_number"] == phone
        #         email_from_redis = json["email"]
        #         redis_key = "user:#{email_from_redis}"
        #         user_data = json
        #         break
        #       end
        #     end
        
        #     if email_from_redis.nil?
        #       user = User.find_by(phone_number: phone)
        #       if user.nil?
        #         render json: { error: 'Session expired or invalid' }, status: :unprocessable_entity and return
        #       end
        #       user_data = user.attributes.slice("name", "email", "gender", "dob", "birth_time", "city")
        #       email = user.email
        #     else
        #       email = email_from_redis
        #     end
        #   end
        
        #   otp = rand(100000..999999).to_s
        #   token = SecureRandom.hex(10)
        
        #   # Store OTP and token in Redis
        #   $redis.set("otp:#{phone || email}", otp, ex: 5.minutes)
        #   $redis.set("token:#{token}", (phone || email), ex: 5.minutes)
        
        #   # Send OTP to the determined email
        #   OtpMailer.with(email: email, otp: otp).send_otp.deliver_later
        
        #   render json: { message: 'OTP sent successfully', otp: otp, token: token }
        # end
        
        
        
        # def verify_otp
        #   phone = params[:phone_number]
        #   entered_otp = params[:otp]
        #   email = params[:email]
        
        #   saved_otp = $redis.get("otp:#{phone}")
        #   if saved_otp.blank? || saved_otp != entered_otp
        #     render json: { error: 'Invalid OTP' }, status: :unauthorized and return
        #   end
        
        #   user_data_json = $redis.get("user:#{email}")
          
        #   if user_data_json.present?
        #     # User is still in Redis — not registered yet
        #     user_data = JSON.parse(user_data_json)
        #     user_data["phone_number"] = phone
        
        #     if User.exists?(email: user_data["email"])
        #       render json: { error: 'Email already exists' }, status: :unprocessable_entity and return
        #     end
        
        #     if User.exists?(phone_number: phone)
        #       render json: { error: 'Phone number already exists' }, status: :unprocessable_entity and return
        #     end
        
        #     user = User.create!(user_data)
        #     $redis.del("user:#{email}")
        #   else
        #     # User is already registered — get from DB
        #     user = User.find_by(email: email)
        
        #     if user.nil?
        #       render json: { error: 'Session expired, please start again' }, status: :unprocessable_entity and return
        #     end
        
        #     # OPTIONAL: If you want to update phone number
        #     # user.update(phone_number: phone) if user.phone_number.blank?
        #   end
        
        #   $redis.del("otp:#{phone}")
        
        #   render json: { message: 'User verified successfully', user: user }
        # end

        def verify_otp
          # token = params[:token]
          entered_otp = params[:otp]
        
          saved_otp = $redis.get("otp_code:#{token}")
          user_data_json = $redis.get("otp_session:#{token}")
        
          if saved_otp.blank? || entered_otp != saved_otp
            render json: { error: 'Invalid OTP or session expired' }, status: :unauthorized and return
          end
        
          if user_data_json.blank?
            render json: { error: 'Session expired or invalid' }, status: :unprocessable_entity and return
          end
        
          user_data = JSON.parse(user_data_json)
          email = user_data["email"]
          phone = user_data["phone_number"]
        
          existing_user = User.find_by(email: email)
          if existing_user.present?
            if existing_user.phone_number != phone
              render json: { error: 'Phone number does not match registered user' }, status: :unprocessable_entity and return
            end
        
            $redis.del("otp_session:#{token}")
            $redis.del("otp_code:#{token}")
            render json: { message: 'User already exists and verified', user: existing_user } and return
          end
        
          if User.exists?(phone_number: phone)
            render json: { error: 'Phone number already exists' }, status: :unprocessable_entity and return
          end
        
          user = User.create!(user_data)
          $redis.del("otp_session:#{token}")
          $redis.del("otp_code:#{token}")
        
      render json: { message: 'User created and verified successfully', user: user }
    end
  end
end
