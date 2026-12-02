<script>
  import { getContext } from 'svelte';
  import { accordionContext } from './Accordion.svelte';

  let { open = $bindable(false), title, summary, children, name, class: className, ...rest } = $props();
  const accordion = getContext(accordionContext);
</script>

<details {...rest} disclosure bind:open name={name ?? accordion?.name} class={className}>
  <summary>{#if summary}{@render summary()}{:else}{title}{/if}</summary>
  <div>{@render children?.()}</div>
</details>

