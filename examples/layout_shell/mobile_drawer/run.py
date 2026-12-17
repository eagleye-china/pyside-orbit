# examples/layout_shell/mobile_drawer/run.py
# NovaMobile × NovaDrawerPanel 官方装配范式启动器
# 运行：python examples/layout_shell/mobile_drawer/run.py
"""NovaMobile 可选左侧抽屉装配范式（路径 A · 零公共面变更）。"""
import sys
from pathlib import Path

from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

from pyside_orbit import init_orbit


def main() -> int:
    app = QGuiApplication(sys.argv)
    app.setApplicationName("orbit-demo-mobile-drawer")
    engine = QQmlApplicationEngine()
    init_orbit(engine)
    engine.load(str(Path(__file__).resolve().parent / "main.qml"))
    if not engine.rootObjects():
        return 1
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
