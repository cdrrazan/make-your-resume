# frozen_string_literal: true

# Manages the signed-in user's resume and renders it as HTML, JSON or PDF.
#
# Every action requires a signed-in user (Devise).
class ResumesController < ApplicationController
  before_action :authenticate_user!

  # GET /resumes
  # Builds an empty resume for the index view.
  # @return [void]
  def index
    @resume = Resume.new
  end

  # POST /resumes
  # Saves the resume with its nested educations, experiences and projects and
  # assigns it to the current user.
  # @return [void] redirects to the resume on success, or to the root page
  def create
    @resume = Resume.new(resume_params)
    @resume.user = current_user
    if @resume.save
      flash[:success] = 'Your CV has been successfully submitted!'
      redirect_to resume_path(@resume)
    else
      flash[:alert] = 'Woops! Looks like there has been an error!'
      redirect_to root_path
    end
  end

  # GET /resumes/new
  # @return [void]
  def new
    @resume = Resume.new
  end

  # GET /resumes/:id, GET /my_cv, GET /resumes/:id.pdf
  #
  # Always shows the current user's own resume, whatever +:id+ is, and sends
  # users without one to the new resume form. The PDF format renders
  # +resumes/resume.html.erb+ in the +pdf+ layout through wicked_pdf.
  # @return [void]
  def show
    if current_user.resume.nil?
      redirect_to new_resume_path
    else
      @resume = current_user.resume
      respond_to do |format|
        format.html
        format.json
        format.pdf do
          render pdf: "resume_#{@resume.fname}",
                 type: 'application/pdf',
                 template: 'resumes/resume.html.erb',
                 disposition: 'inline',
                 layout: 'pdf.html'
        end
      end
    end
  end

  # GET /resumes/:id/edit
  # @return [void]
  def edit
    @resume = Resume.find(params[:id])
  end

  # PATCH/PUT /resumes/:id
  # @return [void] redirects to the resume on success, or back to the edit form
  def update
    @resume = Resume.find(params[:id])
    if @resume.update(resume_params)
      flash[:success] = 'CV has been updated!'
      redirect_to resume_path(@resume)
    else
      redirect_to edit_resume_path
    end
  end

  # DELETE /resumes/:id
  # Deletes the resume along with its educations, experiences and projects.
  # @return [void]
  def destroy
    @resume = Resume.find(params[:id])
    @resume.destroy
    flash[:success] = 'CV was successfully deleted!'
    redirect_to root_path
  end

  private

  # Strong parameters for a resume and its nested records. +_destroy+ lets
  # the Cocoon form remove nested rows.
  # @return [ActionController::Parameters]
  def resume_params
    params.require(:resume).permit(:email, :website, :skill, :interest, :fname, :mname, :lname, :street,
                                   :district, :land, :country, :mobile,
                                   educations_attributes: %i[
                                     id level institute year percentage _destroy
                                   ],

                                   experiences_attributes: [
                                     :id, :company, :position, :jobdetail, :startdate, :enddate, :_destroy,

                                     projects_attributes: %i[
                                       id pname description startdate enddate _destroy
                                     ]

                                   ])
  end
end
