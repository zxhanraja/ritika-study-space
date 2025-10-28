import React, { useState, useEffect } from 'react';

interface LoadingScreenProps {
    isLoading: boolean;
    onComplete: () => void;
}

const LoadingScreen: React.FC<LoadingScreenProps> = ({ isLoading, onComplete }) => {
    const [progress, setProgress] = useState(0);
    const [showHeart, setShowHeart] = useState(false);

    useEffect(() => {
        if (!isLoading) return;

        // Simulate loading progress
        const progressInterval = setInterval(() => {
            setProgress(prev => {
                if (prev >= 100) {
                    clearInterval(progressInterval);
                    return 100;
                }
                return prev + Math.random() * 15;
            });
        }, 100);

        // Show heart at 50% progress
        const heartTimer = setTimeout(() => {
            setShowHeart(true);
        }, 800);

        // Complete loading after animation
        const completeTimer = setTimeout(() => {
            onComplete();
        }, 2500);

        return () => {
            clearInterval(progressInterval);
            clearTimeout(heartTimer);
            clearTimeout(completeTimer);
        };
    }, [isLoading, onComplete]);

    if (!isLoading) return null;

    return (
        <div className="fixed inset-0 bg-black flex items-center justify-center z-50">
            <div className="text-center">
                {/* Yellow Heart */}
                <div className="mb-8">
                    <div
                        className={`transition-all duration-1000 ease-out ${
                            showHeart ? 'scale-100 opacity-100' : 'scale-0 opacity-0'
                        }`}
                    >
                        <svg
                            width="80"
                            height="80"
                            viewBox="0 0 24 24"
                            fill="none"
                            className="mx-auto"
                        >
                            <path
                                d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z"
                                fill="#FFD700"
                            />
                        </svg>
                    </div>
                </div>

                {/* Loading Bar */}
                <div className="w-64 mx-auto">
                    <div className="bg-gray-700 rounded-full h-2 overflow-hidden">
                        <div
                            className="bg-yellow-400 h-full rounded-full transition-all duration-300 ease-out"
                            style={{ width: `${Math.min(progress, 100)}%` }}
                        />
                    </div>
                </div>
            </div>
        </div>
    );
};

export default LoadingScreen;
