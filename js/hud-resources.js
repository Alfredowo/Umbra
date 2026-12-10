export function updateResourceOrder(currentOrder, resources) {
  const available = new Set(resources.filter(resource => resource.count > 0).map(resource => resource.id));
  const nextOrder = currentOrder.filter(id => available.has(id));
  for (const resource of resources) {
    if (resource.count > 0 && !nextOrder.includes(resource.id)) nextOrder.push(resource.id);
  }
  return nextOrder;
}
