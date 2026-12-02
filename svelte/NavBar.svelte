<script>
  import {untrack} from 'svelte';
  import {mountNavbar} from '../answerui/assets/fit.js';

  let {brand, href = '/', label = 'Main navigation', children, end, align = 'start', sticky = false, vivid = false,
    collapse = true, open = $bindable(false), class: className, ...rest} = $props();
  const id = $props.id();
  let bar = $state(), controller = $state.raw();
  $effect(() => {
    if (!bar || !collapse || !children) return;
    const current = controller = mountNavbar(bar, {open: untrack(() => open), onOpenChange: next => open = next});
    return () => { current.dispose(); controller = undefined; };
  });
  $effect(() => controller?.setOpen(open));
</script>

<header {...rest} bind:this={bar} navbar class={className} navbar-align={align} navbar-sticky={sticky || undefined}
  navbar-vivid={vivid || undefined} navbar-collapse={collapse || undefined}>
  <div navbar-row>
    <a navbar-brand {href}>
      {#if typeof brand === 'function'}{@render brand()}{:else}{brand}{/if}
    </a>
    {#if collapse && children}
      <button btn btn-variant="quiet" navbar-toggle type="button" aria-label="Navigation" aria-controls={id}>
        <span aria-hidden="true">{open ? '×' : '☰'}</span>
      </button>
    {/if}
    <nav {id} aria-label={label}>{@render children?.()}</nav>
    {#if end}<div navbar-end>{@render end()}</div>{/if}
  </div>
</header>
