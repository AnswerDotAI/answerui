<script>
  let {value = $bindable(), chars, ...rest} = $props();
</script>

<textarea {...rest} textarea chars={chars != null || undefined} style:--ui-chars={chars} bind:value></textarea>
