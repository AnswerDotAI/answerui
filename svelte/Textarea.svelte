<script>
  let {value = $bindable(), ref = $bindable(), chars, ...rest} = $props();
</script>

<textarea {...rest} bind:this={ref} textarea chars={chars != null || undefined} style:--ui-chars={chars} bind:value></textarea>
