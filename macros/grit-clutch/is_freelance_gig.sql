{% macro is_freelance_gig(search_term_column) %}
    -- Detects freelance and gig economy terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(freelance|freelancer|freelancers|contractor|gig|gigs|upwork|fiverr)\b'
    )
{% endmacro %}