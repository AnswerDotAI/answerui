<script>
  let {value = $bindable(), ref = $bindable(), type = 'text', chars, ...rest} = $props();
</script>

<input {...rest} bind:this={ref} {type} input chars={chars != null || undefined} style:--ui-chars={chars} bind:value />
