<script>
  import Toast from './Toast.svelte';

  let { items = $bindable([]), label = 'Notifications', position = 'top-end', class: className, ...rest } = $props();
  const dismiss = id => { items = items.filter(item => item.id !== id); };
</script>

<div
  {...rest} toaster class={className} toaster-position={position} role="status"
  aria-label={label} aria-live="polite" aria-atomic="false" aria-relevant="additions text"
>
  {#each items as item (item.id)}
    <Toast title={item.title} tone={item.tone} duration={item.duration} ondismiss={() => dismiss(item.id)}>{item.message}</Toast>
  {/each}
</div>
