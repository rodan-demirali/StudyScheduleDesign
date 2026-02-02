<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="StudyScheduleDesign.Default" %>

<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <title>Haftalık Çalışma Programı</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            padding: 0;
            display: flex;
            height: 100vh;
            font-family: sans-serif;
        }

        #sidebar {
            width: 20%;
            background-color: #f4f4f4;
            padding: 10px;
            border-right: 1px solid #ccc;
        }

        #calendar {
            flex: 1;
            display: flex;
            justify-content: space-around;
            padding: 10px;
            background-color: #fafafa;
        }

.day {
    display: flex;
    flex-direction: column;
    flex: 1;
    border: 1px solid #ccc;
    margin: 5px;
    padding: 5px;
    min-height: 150px;
    background-color: white;
    transition: all 0.2s ease;
}

.card {
    padding: 8px;
    margin: 5px 0;
    background-color: #d1e7dd;
    border: 1px solid #0f5132;
    cursor: grab;
    transition: transform 0.1s ease;
}

        .day h3 {
            text-align: center;
        }


        #cardInput {
            width: 100%;
            padding: 5px;
            margin-bottom: 5px;
        }

        #addCardBtn {
            width: 100%;
            padding: 5px;
            background-color: #198754;
            color: white;
            border: none;
            cursor: pointer;
        }

        #addCardBtn:hover {
            background-color: #145c32;
        }

        .card-list {
            margin-top: 15px;
        }
    </style>
</head>
<body>

    <div id="sidebar">
<h3>Kart Oluştur</h3>
<input type="text" id="cardInput" placeholder="Kart içeriği girin. Ör: AYT Matematik">
<label>Kart Rengi:</label>
<input type="color" id="cardColorPicker" value="#d1e7dd" style="width: 100%; margin: 5px 0;">
<button id="addCardBtn">Kart Ekle</button>

        <div class="card-list" id="cardContainer"></div>
    </div>

    <div id="calendar">
        <div class="day" ondragover="allowDrop(event)" ondrop="drop(event)">
            <h3>Pazartesi</h3>
        </div>
        <div class="day" ondragover="allowDrop(event)" ondrop="drop(event)">
            <h3>Salı</h3>
        </div>
        <div class="day" ondragover="allowDrop(event)" ondrop="drop(event)">
            <h3>Çarşamba</h3>
        </div>
        <div class="day" ondragover="allowDrop(event)" ondrop="drop(event)">
            <h3>Perşembe</h3>
        </div>
        <div class="day" ondragover="allowDrop(event)" ondrop="drop(event)">
            <h3>Cuma</h3>
        </div>
        <div class="day" ondragover="allowDrop(event)" ondrop="drop(event)">
            <h3>Cumartesi</h3>
        </div>
        <div class="day" ondragover="allowDrop(event)" ondrop="drop(event)">
            <h3>Pazar</h3>
        </div>
    </div>

    <script>
        document.getElementById("addCardBtn").addEventListener("click", function () {
            const input = document.getElementById("cardInput");
            const colorInput = document.getElementById("cardColorPicker");
            const value = input.value.trim();
            const color = colorInput.value;

            if (value !== "") {
                const card = document.createElement("div");
                card.className = "card";
                card.draggable = true;
                card.textContent = value;
                card.style.backgroundColor = color;
                card.style.border = "1px solid #333";
                card.style.color = getContrastYIQ(color); 

                card.addEventListener("dragstart", drag);
                card.addEventListener("click", () => card.remove());
                document.getElementById("cardContainer").appendChild(card);
                input.value = "";
            }
        });

        function getContrastYIQ(hexcolor) {
            hexcolor = hexcolor.replace("#", "");
            const r = parseInt(hexcolor.substr(0, 2), 16);
            const g = parseInt(hexcolor.substr(2, 2), 16);
            const b = parseInt(hexcolor.substr(4, 2), 16);
            const yiq = ((r * 299) + (g * 587) + (b * 114)) / 1000;
            return (yiq >= 128) ? 'black' : 'white';
        }

        let draggedElementContent = null;
        let draggedCard = null;

        function drag(event) {
            draggedElementContent = event.target.textContent;
            draggedCard = event.target;
        }

        function allowDrop(event) {
            event.preventDefault();
        }


        function drop(event) {
            event.preventDefault();
            const dropZone = event.currentTarget;

            if (!draggedCard) return;

            const isFromSidebar = draggedCard.parentNode.id === "cardContainer";
            let cardToInsert;

            if (isFromSidebar) {
                cardToInsert = createCardElement(
                    draggedElementContent,
                    draggedCard.style.backgroundColor,
                    draggedCard.style.color
                );
            } else {
                cardToInsert = draggedCard;
            }

            const mouseY = event.clientY;
            const cards = Array.from(dropZone.querySelectorAll(".card"));

            if (cards.length === 0) {
                dropZone.appendChild(cardToInsert);
                return;
            }

            let inserted = false;
            for (let i = 0; i < cards.length; i++) {
                const rect = cards[i].getBoundingClientRect();
                const cardMiddleY = rect.top + rect.height / 2;

                if (mouseY < cardMiddleY) {
                    dropZone.insertBefore(cardToInsert, cards[i]);
                    inserted = true;
                    break;
                }
            }

            if (!inserted) {
                dropZone.appendChild(cardToInsert);
            }
        }


        function dropOnCard(event) {
            event.preventDefault();
            event.stopPropagation(); 

            const targetCard = event.target;

            if (!draggedCard || draggedCard === targetCard) return;

            const isFromSidebar = draggedCard.parentNode.id === "cardContainer";
            const parent = targetCard.parentNode;

            let cardToInsert;

            if (isFromSidebar) {
                cardToInsert = createCardElement(
                    draggedCard.textContent,
                    draggedCard.style.backgroundColor,
                    draggedCard.style.color
                );
            } else {
                cardToInsert = draggedCard;
            }

            parent.insertBefore(cardToInsert, targetCard);
        }

        function createCardElement(content, bgColor, textColor) {
            const card = document.createElement("div");
            card.className = "card";
            card.textContent = content;
            card.draggable = true;
            card.style.backgroundColor = bgColor;
            card.style.color = textColor;
            card.style.border = "1px solid #333";

            card.addEventListener("dragstart", drag);
            card.addEventListener("click", () => card.remove());

            card.addEventListener("dragover", allowDrop);
            card.addEventListener("drop", dropOnCard);

            return card;
        }



    </script>

</body>
</html>
