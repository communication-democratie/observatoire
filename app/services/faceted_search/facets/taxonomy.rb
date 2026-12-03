module FacetedSearch
  class Facets::Taxonomy < Facets::DefaultList
    attr_reader :taxonomy

    def initialize(name, params, facets, options)
      @name = name
      @params = params
      @facets = facets
      @options = options
      @taxonomy = options[:taxonomy]
    end

    def title
      taxonomy.to_s
    end

    # Catégories ayant des résultats avec les autres filtres, plus les catégories sélectionnées
    # (comme DefaultList#values). Semi-jointure, sans DISTINCT, chargée une seule fois.
    def values
      @values ||= begin
        results = params_array.blank? ? facets.results : facets.results_except(param_name)
        with_results = Category.joins(:problems)
                               .where(problems: { id: results.unscope(:order, :select).select(:id) })
                               .select(:id)
        categories = taxonomy.categories.ordered
        categories.where(id: with_results).or(categories.where(slug: params_array)).load
      end
    end

    def find_by
      :slug
    end

    # Semi-jointure (WHERE problems.id IN (sous-requête)) plutôt qu'une jointure :
    # les lignes ne sont pas multipliées, et plusieurs taxonomies se combinent (ET entre taxonomies,
    # OU entre les catégories d'une taxonomie). Avec une jointure, deux taxonomies portaient
    # sur la même ligne de categories et ne renvoyaient jamais rien.
    def add_scope(scope)
      return scope if params_array.blank?
      ids = Problem.unscoped
                   .joins(:categories)
                   .where(categories: { taxonomy_id: taxonomy.id, slug: params_array })
                   .select(:id)
      scope.where(id: ids)
    end
  end
end
