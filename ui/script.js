window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.action === "updateBagSlots") {
        const container = document.getElementById('bag-container');
        const slotsGrid = document.getElementById('bag-slots');

        if (data.active) {
            container.classList.remove('hidden');
            slotsGrid.innerHTML = '';

            for (let i = 1; i <= data.extraSlots; i++) {
                const slotElem = document.createElement('div');
                slotElem.classList.add('slot');
                slotElem.dataset.slot = i;

                const item = data.items && data.items[i.toString()];

                if (item) {
                    slotElem.innerHTML = `
                        <div class="item-name" style="color:#fff; font-size:10px;">${item.name}</div>
                        <div class="item-count">x${item.count}</div>
                    `;
                }

                // Permite arrastrar ítems a la casilla
                slotElem.addEventListener('dragover', (e) => e.preventDefault());
                slotElem.addEventListener('drop', (e) => {
                    e.preventDefault();
                    fetch(`https://${GetParentResourceName()}/moveItemToBag`, {
                        method: 'POST',
                        body: JSON.stringify({
                            toBagSlot: i,
                            isStoring: true
                        })
                    });
                });

                slotsGrid.appendChild(slotElem);
            }
        } else {
            container.classList.add('hidden');
            slotsGrid.innerHTML = '';
        }
    }
});
