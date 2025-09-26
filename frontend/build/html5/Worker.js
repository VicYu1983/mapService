// worker.js

// 接收主線程的消息
self.onmessage = function(event) {
    const data = event.data;

    // 模擬一個計算密集型任務
    let result = 0;
    for (let i = 0; i < data.iterations; i++) {
        result += Math.sqrt(i);
		console.log(result)
    }

    // 將結果發送回主線程
    self.postMessage(result);
};