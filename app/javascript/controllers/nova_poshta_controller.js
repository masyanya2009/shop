import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["city", "warehouse"]

    connect() {
        // 1. Ініціалізуємо Tom Select для міст (перевіряємо, чи не створено його раніше)
        if (!this.cityTarget.tomselect) {
            this.citySelect = new window.TomSelect(this.cityTarget, {
                create: false,
                placeholder: "Почніть вводити назву міста...",
                maxOptions: 50 // Обмеження, щоб браузер не виснув на списку з тисяч міст
            });
        } else {
            this.citySelect = this.cityTarget.tomselect;
        }

        // 2. Ініціалізуємо Tom Select для відділень
        if (!this.warehouseTarget.tomselect) {
            this.warehouseSelect = new window.TomSelect(this.warehouseTarget, {
                create: false,
                placeholder: "Спочатку оберіть місто..."
            });
        } else {
            this.warehouseSelect = this.warehouseTarget.tomselect;
        }
    }

    async loadWarehouses() {
        const cityRef = this.citySelect.getValue();

        // Очищаємо список відділень при зміні міста
        this.warehouseSelect.clear();
        this.warehouseSelect.clearOptions();

        if (!cityRef) {
            this.warehouseSelect.settings.placeholder = "Спочатку оберіть місто...";
            this.warehouseSelect.inputState();
            return;
        }

        // Показуємо статус завантаження
        this.warehouseSelect.disable();
        this.warehouseSelect.settings.placeholder = "Завантаження відділень...";
        this.warehouseSelect.inputState();

        try {
            const response = await fetch(`/orders/get_warehouses?city_ref=${cityRef}`);

            if (!response.ok) throw new Error("Помилка сервера");

            const data = await response.json();

            if (data && data.length > 0) {
                // Формуємо масив нових опцій
                const options = data.map(w => ({ value: w.Ref, text: w.Description }));

                // Додаємо опції в Tom Select
                this.warehouseSelect.addOptions(options);
                this.warehouseSelect.settings.placeholder = "Оберіть відділення";
            } else {
                this.warehouseSelect.settings.placeholder = "Відділень не знайдено";
            }

        } catch (error) {
            console.error("Помилка завантаження:", error);
            this.warehouseSelect.settings.placeholder = "Помилка завантаження";
        } finally {
            // Знімаємо блокування з поля
            this.warehouseSelect.enable();
            this.warehouseSelect.inputState();
        }
    }
}