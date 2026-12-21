<script>
  import {tick, untrack} from 'svelte';
  import {ChevronRight, FolderTree} from '@lucide/svelte';
  import {watchInlineFit} from '../answerui/assets/fit.js';
  import DropdownMenu from './DropdownMenu.svelte';
  import IconButton from './IconButton.svelte';
  import MenuItem from './MenuItem.svelte';

  let {items, label = 'Breadcrumb', collapseLabel = 'Parent items', children, class: className, ...rest} = $props();
  const parents = $derived(items.slice(0, -1)), current = $derived(items.at(-1));
  let host = $state(), row = $state(), links = $state(), menu = $state(), compact = $state(false), open = $state(false);
  $effect(() => {
    if (host && row) return untrack(() => watchInlineFit(host, row, fit));
  });
  function fit(next) {
    if (next === compact) return;
    const keepFocus = open || (compact ? menu : links)?.contains(host.ownerDocument.activeElement);
    open = false;
    compact = next;
    if (keepFocus) tick().then(() => (compact ? menu?.querySelector('button') : links?.querySelector('a'))?.focus({preventScroll: true}));
  }
</script>

<nav {...rest} bind:this={host} class={className} aria-label={label} breadcrumb data-compact={compact ? '' : undefined}>
  <div bind:this={row} breadcrumb-row>
    {#if parents.length}
      <span bind:this={menu} breadcrumb-collapse inert={!compact}>
        <DropdownMenu bind:open>
          {#snippet trigger(props)}<IconButton {...props} label={collapseLabel} variant="secondary" size="sm"><FolderTree size={16}/></IconButton>{/snippet}
          {#each parents as item}<MenuItem href={item.href}><span breadcrumb-ancestor>{item.label}</span></MenuItem>{/each}
        </DropdownMenu>
      </span>
      <span bind:this={links} breadcrumb-parents inert={compact}>
        {#each parents as item}<a href={item.href}>{item.label}</a><ChevronRight size={12} aria-hidden="true" />{/each}
      </span>
    {/if}
    {#if current}<span breadcrumb-current aria-current="page">{current.label}</span>{/if}
    {@render children?.()}
  </div>
</nav>
