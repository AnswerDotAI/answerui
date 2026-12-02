<script>
  let {value = $bindable(), type = 'text', chars, ...rest} = $props();
</script>

<input {...rest} {type} input chars={chars != null || undefined} style:--ui-chars={chars} bind:value />
