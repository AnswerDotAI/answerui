<script>
  let {value = $bindable(), min = 0, max = 100, step = 1, ...rest} = $props();
  const fill = $derived(+max > +min ? Math.max(0, Math.min(100, ((value ?? (+min + +max) / 2) - min) / (max - min) * 100)) : 0);
</script>

<input {...rest} type="range" range {min} {max} {step} bind:value style:--ui-range-fill={`${fill}%`} />
