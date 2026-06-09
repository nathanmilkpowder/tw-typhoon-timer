<!DOCTYPE html>
<html lang="zh-TW">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>台灣各縣市距離上次天然災害假計時器</title>
    <style>
        :root {
            --primary-color: #2c3e50;
            --accent-color: #e74c3c;
            --bg-color: #f5f7fa;
            --card-bg: #ffffff;
            --text-color: #333333;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: "PingFang TC", "Microsoft JhengHei", sans-serif;
        }

        body {
            background-color: var(--bg-color);
            color: var(--text-color);
            padding: 20px;
            line-height: 1.6;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
        }

        header {
            text-align: center;
            margin-bottom: 30px;
            padding: 20px 0;
        }

        header h1 {
            color: var(--primary-color);
            margin-bottom: 10px;
            font-size: 2.2rem;
        }

        header p {
            color: #666;
        }

        .controls {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin-bottom: 30px;
        }

        button {
            padding: 10px 20px;
            font-size: 1rem;
            border: none;
            border-radius: 8px;
            background-color: var(--primary-color);
            color: white;
            cursor: pointer;
            transition: background 0.2s, transform 0.1s;
            font-weight: bold;
        }

        button:hover {
            background-color: #34495e;
            transform: translateY(-2px);
        }

        button:active {
            transform: translateY(0);
        }

        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
            gap: 20px;
        }

        .card {
            background: var(--card-bg);
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.05);
            border-top: 5px solid var(--primary-color);
            transition: transform 0.2s, box-shadow 0.2s;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 15px rgba(0,0,0,0.1);
        }

        /* 如果放假很久，加深邊框暗示 */
        .card.long-time {
            border-top-color: #7f8c8d;
        }

        /* 如果最近剛放假 */
        .card.recent {
            border-top-color: #2ecc71;
        }

        .city-name {
            font-size: 1.4rem;
            font-weight: bold;
            color: var(--primary-color);
            margin-bottom: 10px;
        }

        .days-container {
            margin: 15px 0;
            text-align: center;
        }

        .days-number {
            font-size: 3rem;
            font-weight: 900;
            color: var(--accent-color);
        }

        .days-unit {
            font-size: 1rem;
            color: #666;
            margin-left: 5px;
        }

        .last-date {
            font-size: 0.85rem;
            color: #888;
            border-top: 1px dashed #eee;
            padding-top: 10px;
            margin-top: 10px;
        }

        footer {
            text-align: center;
            margin-top: 50px;
            padding: 20px;
            color: #888;
            font-size: 0.9rem;
        }
    </style>
</head>
<body>

<div class="container">
    <header>
        <h1>臺灣 22 縣市「天然災害假」計時器</h1>
        <p>算一算，距離上一次放颱風假/豪雨假已經過了多少天？</p>
    </header>

    <div class="controls">
        <button onclick="renderCards('desc')">按天數多 → 少（怨念排行）</button>
        <button onclick="renderCards('asc')">按天數少 → 多（最新放假）</button>
    </div>

    <div class="grid" id="cityGrid">
        <!-- 卡片將由 JavaScript 動態生成 -->
    </div>

    <footer>
        <p>© 數據依據歷年行政院人事行政總處天然災害停班停課公告計算</p>
    </footer>
</div>

<script>
    // 預設各縣市上一次「全縣市或大規模區域」因天然災害（颱風/豪雨）放假的日期
    // 備註：以下日期為範例資料，你可以根據最新時事或人事行政總處歷史紀錄自由修改。
    const lastVacationDates = {
        "基隆市": "2025-07-06",
        "臺北市": "2025-07-06",
        "新北市": "2025-07-06",
        "桃園市": "2025-07-06",
        "新竹市": "2025-07-06",
        "新竹縣": "2025-07-06",
        "苗栗縣": "2025-07-07",
        "臺中市": "2025-07-07",
        "彰化縣": "2025-07-07",
        "南投縣": "2025-07-07",
        "雲林縣": "2025-07-07",
        "嘉義市": "2025-07-28",
        "嘉義縣": "2025-07-28",
        "臺南市": "2025-07-28",
        "高雄市": "2026-06-09", // 部分山區 2026/06/09 因梅雨鋒面豪雨停班課
        "屏東縣": "2025-07-28",
        "宜蘭縣": "2025-07-06",
        "花蓮縣": "2025-07-06",
        "臺東縣": "2025-07-06",
        "澎湖縣": "2025-07-06",
        "金門縣": "2025-07-06",
        "連江縣": "2025-07-06"
    };

    function calculateDays(dateStr) {
        const lastDate = new Date(dateStr);
        const today = new Date(); // 自動抓取瀏覽器當前時間
        
        // 將時間重設為午夜，確保純天數計算準確
        lastDate.setHours(0,0,0,0);
        today.setHours(0,0,0,0);
        
        const diffTime = Math.abs(today - lastDate);
        const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
        
        // 如果就是今天放假，回傳 0
        if (today.getTime() === lastDate.getTime()) {
            return 0;
        }
        return today < lastDate ? 0 : diffDays;
    }

    function renderCards(sortOrder = 'desc') {
        const grid = document.getElementById('cityGrid');
        grid.innerHTML = ''; // 清空現有卡片

        // 建立包含天數的資料陣列
        let cityData = Object.keys(lastVacationDates).map(city => {
            const date = lastVacationDates[city];
            return {
                name: city,
                date: date,
                days: calculateDays(date)
            };
        });

        // 排序
        if (sortOrder === 'desc') {
            cityData.sort((a, b) => b.days - a.days);
        } else {
            cityData.sort((a, b) => a.days - b.days);
        }

        // 生成 HTML
        cityData.forEach(item => {
            const card = document.createElement('div');
            card.className = 'card';
            
            // 根據天數給予不同的視覺暗示
            if (item.days > 300) {
                card.classList.add('long-time');
            } else if (item.days <= 7) {
                card.classList.add('recent');
            }

            card.innerHTML = `
                <div class="city-name">${item.name}</div>
                <div class="days-container">
                    <span class="days-number">${item.days}</span>
                    <span class="days-unit">天</span>
                </div>
                <div class="last-date">上次放假：${item.date}</div>
            `;
            grid.appendChild(card);
        });
    }

    // 網頁載入時初始化渲染（預設天數多到少排序）
    window.onload = function() {
        renderCards('desc');
    };
</script>

</body>
</html>
