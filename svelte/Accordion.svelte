<script module>
  export const accordionContext = Symbol('accordion');
</script>

<script>
  import { setContext } from 'svelte';

  let { multiple = false, children, class: className, ...rest } = $props();
  const id = $props.id();
  setContext(accordionContext, { get name() { return multiple ? undefined : id; } });
</script>

<div {...rest} accordion class={className}>{@render children?.()}</div>
