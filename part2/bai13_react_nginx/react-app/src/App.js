import React, { useState, useEffect } from 'react';
import './App.css';

function App() {
    const [count, setCount] = useState(0);
    const [health, setHealth] = useState('Checking...');

    useEffect(() => {
        fetch('/health')
            .then((res) => res.text())
            .then((data) => setHealth(data))
            .catch((err) => setHealth('Error: ' + err.message));
    }, []);

    return (
        <div className="App">
            <header className="App-header">
                <h1>React + Docker + Nginx</h1>
                <p>Bài 13: Chạy React với Nginx</p>

                <div className="card">
                    <h2>Counter Demo</h2>
                    <p>Count: {count}</p>
                    <button onClick={() => setCount(count + 1)}>
                        Increment
                    </button>
                    <button onClick={() => setCount(0)}>🔄 Reset</button>
                </div>

                <div className="status">
                    <h3>System Status</h3>
                    <p>
                        Health Check: <strong>{health}</strong>
                    </p>
                    <p>Container: react_nginx_app</p>
                    <p>Port: 8085</p>
                    <p>Time: {new Date().toLocaleString()}</p>
                </div>
            </header>
        </div>
    );
}

export default App;
