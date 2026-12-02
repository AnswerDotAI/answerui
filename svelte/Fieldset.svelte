<script>
  let {legend, children, ...rest} = $props();
</script>

<fieldset {...rest} fieldset>
  <legend>{legend}</legend>
  {@render children?.()}
</fieldset>
