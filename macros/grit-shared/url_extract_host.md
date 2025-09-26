{% docs url_extract_host__description %}

Extracts the host component from a URL.

This macro uses BigQuery's native `net.host` function when running on BigQuery, and falls back to string manipulation for other database adapters.

{% enddocs %}

{% docs url_extract_host__argument_url__description %}
The URL string to extract the host from. Can be a full URL with protocol (http://, https://, android-app://) or a domain path.

{% enddocs %}
