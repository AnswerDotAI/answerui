<script>
  let {width, height, class: className, ...rest} = $props();
</script>

<span {...rest} skeleton class={className} aria-hidden="true" style:width style:height></span>
