{% macro success_amount(amount_col, status_col) %}
    sum(if({{ status_col }} = 'SUCCESS', {{ amount_col }}, 0))
{% endmacro %}