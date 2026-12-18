class ProjectDocumentsController < ApplicationController
  before_action :set_document, only: %i[show edit update destroy download]

  def index
    @category   = ProjectDocument.categories.key?(params[:category]) ? params[:category] : nil
    @project_id = params[:project_id].presence&.to_i
    @query      = params[:q].to_s.strip.first(100)

    docs = policy_scope(ProjectDocument).in_active_projects
                                         .includes(:project, :uploaded_by)
                                         .with_attached_file
    docs = docs.where(category: @category)     if @category
    docs = docs.where(project_id: @project_id) if @project_id
    if @query.present?
      docs = docs.where("project_documents.title ILIKE ?",
                        "%#{ProjectDocument.sanitize_sql_like(@query)}%")
    end

    @documents       = docs.order(created_at: :desc).limit(200)
    @filter_projects = policy_scope(Project).active.order(:name)
  end

  def show
    authorize @document
  end

  def new
    @document = ProjectDocument.new(project: upload_projects.find_by(id: params[:project_id]))
    authorize @document
    load_projects
  end

  def create
    project   = upload_projects.find_by(id: params.dig(:project_document, :project_id))
    @document = ProjectDocument.new(document_params.except(:project_id))
    @document.project     = project
    @document.uploaded_by = current_user

    if project.nil?
      skip_authorization          # nothing to authorize yet: show the validation errors
      @document.valid?
      load_projects
      return render :new, status: :unprocessable_entity
    end

    authorize @document

    if @document.save
      audit!("document.uploaded", @document, metadata: audit_data(@document))
      redirect_to @document, notice: "Document uploaded."
    else
      load_projects
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @document
  end

  def update
    authorize @document

    if @document.update(update_params)
      audit!("document.updated", @document,
             metadata: { title: @document.title, project: @document.project.name })
      redirect_to @document, notice: "Document updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @document
    project = @document.project
    data    = audit_data(@document)   # read before the file is purged

    @document.destroy
    audit!("document.deleted", @document, metadata: data)
    redirect_to project_path(project), notice: "Document deleted."
  end

  def download
    authorize @document
    audit!("document.downloaded", @document,
           metadata: { title: @document.title, project: @document.project.name })

    send_data @document.file.download,
              filename:    @document.file.filename.to_s,
              type:        @document.file.content_type,
              disposition: "attachment"
  end

  private

  def set_document
    @document = policy_scope(ProjectDocument).find(params[:id])
  end

  # Active projects this user may upload to
  def upload_projects
    policy_scope(Project).active
  end

  def load_projects
    @projects = upload_projects.order(:name)
  end

  def document_params
    params.require(:project_document).permit(:title, :category, :description, :file, :project_id)
  end

  def update_params
    params.require(:project_document).permit(:title, :category, :description)
  end

  def audit_data(document)
    { title: document.title, project: document.project.name, category: document.category,
      file: document.file.filename.to_s, size: helpers.number_to_human_size(document.file.byte_size) }
  end
end
