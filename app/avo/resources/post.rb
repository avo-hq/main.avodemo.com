class Avo::Resources::Post < Avo::BaseResource
  self.hotkey = "r p"
  self.icon = "heroicons/outline/newspaper"
  self.description = "Demo resource showcasing grid view, rich-text body, tags, file attachments, and discreet information."
  self.title = :name
  self.search = {
    query: -> do
      query.ransack(id_eq: params[:q], name_cont: params[:q], body_cont: params[:q], m: "or").result(distinct: false)
    end
  }
  self.includes = [:user]
  self.attachments = [:cover_photo]
  self.default_view_type = :grid

  self.grid_view = {
    card: -> {
      body = begin
        ActionView::Base.full_sanitizer.sanitize(record.body).truncate 130
      rescue
        ""
      end
      {
        title: record.name,
        cover_url: record.cdn_cover_photo,
        body:
      }
    }
  }

  self.discreet_information = [
    :timestamps,
    {
      title: -> { sanitize("Product is <strong>#{record.published_at ? "published" : "draft"}</strong>", tags: %w[strong]) },
      icon: -> { "tabler/outline/#{record.published_at ? "eye" : "eye-off"}" }
    },
    {
      text: -> { record.published_at ? "✅" : "🙄" },
      title: -> { "Post is #{record.published_at ? "published" : "draft"}. Click to toggle." },
      url: -> {
        Avo::Actions::TogglePublished.path(
          resource: resource,
          arguments: {
            records: Array.wrap(record.id),
            confirmation: false
          }
        )
      },
      data: Avo::BaseAction::DATA_ATTRIBUTES
    }
  ]

  def fields
    field :id, as: :id
    field :name, as: :text, required: true, sortable: true
    field :body,
      as: :rhino
    field :lexxy_body, as: :lexxy, name: "Lexxy body", always_show: true
    field :trix_body, as: :trix, name: "Trix body", always_show: true
    field :tags,
      as: :tags,
      # readonly: true,
      acts_as_taggable_on: :tags,
      close_on_select: false,
      placeholder: "add some tags",
      suggestions: -> { Post.tags_suggestions },
      enforce_suggestions: true,
      help: "The only allowed values here are `one`, `two`, and `three`"
    field :cover_photo, as: :file, is_image: true, as_avatar: :rounded, hide_on: [:index], full_width: true, accept: "image/*"
    field :cdn_cover_photo, as: :external_image, name: 'Cover photo', required: true, only_on: [:index], link_to_record: true, as_avatar: :rounded
    field :audio, as: :file, is_audio: true, accept: "audio/*"
    field :excerpt, as: :text, hide_on: :all, as_description: true do
      ActionView::Base.full_sanitizer.sanitize(record.body).truncate 130
    rescue
      ""
    end

    field :is_featured, as: :boolean, visible: -> { context[:user].admin? }
    field :is_published, as: :boolean do
      record.published_at.present?
    end
    field :dev, as: :heading, label: '<div class="text-gray-300 uppercase font-bold">DEV</div>', as_html: true
    field :user, as: :belongs_to, meta: { searchable: false }, placeholder: '—'

    field :status, as: :select, enum: ::Post.statuses

    field :comments, as: :has_many
  end

  def filters
    filter Avo::Filters::Featured
    filter Avo::Filters::Published
  end

  def actions
    action Avo::Actions::TogglePublished
    action Avo::Actions::UnauthorizedAction
  end

  STATUS_TONES = {"draft" => :muted, "published" => :success, "archived" => :danger}.freeze

  # What the chip carries when the assistant names one of these in the chat.
  def chip
    part resource.avatar
    part resource.record_title
    part record.status, tone: STATUS_TONES[record.status.to_s]
  end
end
