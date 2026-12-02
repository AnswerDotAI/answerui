<script>
  let {class: className, children, ...rest} = $props();
</script>

<dl {...rest} summary-list class={className}>{@render children?.()}</dl>
