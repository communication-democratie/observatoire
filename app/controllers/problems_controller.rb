class ProblemsController < ApplicationController
  def index
    @facets = Problem::Facets.new params[:facets]
    # Au-delà de FacetedSearch::Facets.max_selected_values, la requête ne vient pas des liens de la page
    head :bad_request and return if @facets.too_many_selected_values?
    @problems = @facets.results.ordered.page params[:page]
    breadcrumb
    add_breadcrumb 'Publicités signalées', problems_path
  end

  def analyzed
    @taxonomy = Taxonomy.find_by(slug: 'mauvaises-pratiques')
    @categories = @taxonomy.categories.ordered
    breadcrumb
    add_breadcrumb 'Nos analyses'
  end

  def show
    scope = Problem.with_reports_visible_in_front
    @problem = scope.find_by(slug: params.expect(:id))
    @problem ||= scope.find(params.expect(:id))
    breadcrumb
    if @problem.important?
      add_breadcrumb 'Nos analyses', analyzed_problems_path
    else
      add_breadcrumb 'Publicités signalées', problems_path
    end
    add_breadcrumb @problem
  end
end
