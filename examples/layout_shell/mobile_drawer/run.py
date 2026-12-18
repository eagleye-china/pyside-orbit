# examples/layout_shell/mobile_drawer/run.py
# NovaMobile 内置可选左侧抽屉演示启动器（0.5.0 路径 B）
# 运行：python examples/layout_shell/mobile_drawer/run.py
"""NovaMobile 内置可选抽屉演示（0.5.0 · showDrawer / drawerSlot / toggleDrawer）。"""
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
