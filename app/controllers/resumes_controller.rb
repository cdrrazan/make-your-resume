# Manages the signed-in user's resume and renders it as HTML or PDF.
#
# A user has at most one resume, so every action works on
# +current_user.resume+ and ignores the +:id+ in the URL. That also means
# nobody can read or change another user's resume by guessing an id.
class ResumesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_resume, only: %i[show edit update destroy]
  before_action :redirect_existing_resume, only: %i[new create]

  # GET /resumes
  # There's only one resume per user, so the index is the resume itself.
  # @return [void]
  def index
    redirect_to my_cv_path
  end

  # GET /resumes/:id, GET /my_cv and GET /resumes/:id.pdf
  # @return [void]
  def show
    respond_to do |format|
      format.html
      format.pdf do
        send_data ResumePdf.new(@resume).render,
                  filename: "resume_#{@resume.fname.parameterize}.pdf",
                  type: "application/pdf",
                  disposition: "inline"
      end
    end
  end

  # GET /resumes/new
  # @return [void]
  def new
    @resume = current_user.build_resume
    @resume.educations.build
    @resume.experiences.build
  end

  # POST /resumes
  # Saves the resume with its nested educations, experiences and projects.
  # @return [void]
  def create
    @resume = current_user.build_resume(resume_params)

    if @resume.save
      redirect_to my_cv_path, notice: "Your resume has been saved."
    else
      render :new, status: :unprocessable_content
    end
  end

  # GET /resumes/:id/edit
  # @return [void]
  def edit; end

  # PATCH/PUT /resumes/:id
  # @return [void]
  def update
    if @resume.update(resume_params)
      redirect_to my_cv_path, notice: "Your resume has been updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  # DELETE /resumes/:id
  # Deletes the resume along with its educations, experiences and projects.
  # @return [void]
  def destroy
    @resume.destroy!
    redirect_to root_path, notice: "Your resume has been deleted.", status: :see_other
  end

  private

  # Loads the current user's resume, or sends them to the new resume form.
  # @return [void]
  def set_resume
    @resume = current_user.resume
    redirect_to new_resume_path if @resume.nil?
  end

  # A user has only one resume, so the new form is skipped once it exists.
  # @return [void]
  def redirect_existing_resume
    redirect_to my_cv_path if current_user.resume&.persisted?
  end

  # Strong parameters for a resume and its nested records. +_destroy+ lets
  # the form remove nested rows.
  # @return [ActionController::Parameters]
  def resume_params
    params.expect(
      resume: [
        :fname, :mname, :lname, :street, :district, :country, :land, :mobile,
        :email, :website, :skill, :interest,
        educations_attributes: [ [ :id, :level, :institute, :year, :percentage, :_destroy ] ],
        experiences_attributes: [ [
          :id, :company, :position, :jobdetail, :startdate, :enddate, :_destroy,
          projects_attributes: [ [ :id, :pname, :description, :startdate, :enddate, :_destroy ] ]
        ] ]
      ]
    )
  end
end
