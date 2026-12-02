<script>
  import Button from './Button.svelte';

  let {label, children, ...rest} = $props();
</script>

<Button {...rest} btn-icon aria-label={label} {children} />
