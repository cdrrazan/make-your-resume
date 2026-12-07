# frozen_string_literal: true

# Scaffold-generated controller for users.
#
# Only +show+ is routed (+resources :users, only: [:show]+); the other
# actions are unreachable. Sign up and account editing go through Devise.
class UsersController < ApplicationController
  before_action :set_user, only: %i[show edit update destroy]

  # Lists every user. Not routed.
  # @return [void]
  def index
    @users = User.all
  end

  # GET /users/:id and GET /users/:id.json
  # @return [void]
  def show; end

  # Builds a new user. Not routed.
  # @return [void]
  def new
    @user = User.new
  end

  # Edit form for a user. Not routed.
  # @return [void]
  def edit; end

  # Creates a user. Not routed.
  # @return [void]
  def create
    @user = User.new(user_params)

    respond_to do |format|
      if @user.save
        format.html { redirect_to @user, notice: 'User was successfully created.' }
        format.json { render :show, status: :created, location: @user }
      else
        format.html { render :new }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  # Updates a user. Not routed.
  # @return [void]
  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to @user, notice: 'User was successfully updated.' }
        format.json { render :show, status: :ok, location: @user }
      else
        format.html { render :edit }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  # Deletes a user. Not routed.
  # @return [void]
  def destroy
    @user.destroy
    respond_to do |format|
      format.html { redirect_to users_url, notice: 'User was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private

  # Loads the user from +params[:id]+.
  # @raise [ActiveRecord::RecordNotFound] if no user has that id
  # @return [User]
  def set_user
    @user = User.find(params[:id])
  end

  # Strong parameters for a user. +:name+ is permitted but the users table
  # has no +name+ column.
  # @return [ActionController::Parameters]
  def user_params
    params.require(:user).permit(:name, :id)
  end
end
