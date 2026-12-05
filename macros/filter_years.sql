{% macro filter_years(column, start_year, end_year) %}
    {{ column }} >= date({{ start_year }}, 1, 1)
    and {{ column }} < date({{ end_year }} + 1, 1, 1)
{% endmacro %}