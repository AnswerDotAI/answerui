<script>
  import {X} from '@lucide/svelte';
  import IconButton from './IconButton.svelte';
  let {tone = 'info', dismissible = false, dismissed = $bindable(false), ondismiss, class: className, children, ...rest} = $props();
  function dismiss() { dismissed = true; ondismiss?.(); }
</script>

{#if !dismissed}
  <div {...rest} alert class={className} ui-tone={tone}>
    <div stack>{@render children?.()}</div>
    {#if dismissible}<IconButton variant="quiet" size="sm" label="Dismiss" onclick={dismiss}><X size={16} /></IconButton>{/if}
  </div>
{/if}

