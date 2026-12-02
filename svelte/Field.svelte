<script>
  const uid = $props.id();
  let {label, hint = '', error = '', id = uid, describedby = '', inline = false, children, ...rest} = $props();
  const description = $derived([describedby, hint && `${id}-hint`, error && `${id}-error`].filter(Boolean).join(' ') || undefined);
</script>

<div {...rest} field field-inline={inline || undefined}>
  <label for={id}>{label}</label>
  <div field-control>
    {@render children?.({id, 'aria-describedby': description, 'aria-invalid': !!error || undefined})}
  </div>
  {#if hint}<small id={`${id}-hint`}>{hint}</small>{/if}
  {#if error}<small id={`${id}-error`} ui-tone="danger">{error}</small>{/if}
</div>
