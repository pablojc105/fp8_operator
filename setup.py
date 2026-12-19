from setuptools import setup, find_packages

with open("README.md", "r", encoding="utf-8") as fh:
    long_description = fh.read()

with open("requirements.txt", "r", encoding="utf-8") as fh:
    requirements = [line.strip() for line in fh if line.strip() and not line.startswith("#")]

setup(
    name="floatingpoint",
    version="0.1.0",
    author="Your Name",
    author_email="your.email@example.com",
    description="FP8 Python models and SystemVerilog adders for E4M3 and E5M2",
    long_description=long_description,
    long_description_content_type="text/markdown",
    url="https://github.com/yourusername/FloatingPoint",
    project_urls={
        "Bug Tracker": "https://github.com/yourusername/FloatingPoint/issues",
        "Documentation": "https://github.com/yourusername/FloatingPoint/docs",
        "Source Code": "https://github.com/yourusername/FloatingPoint",
    },
    packages=find_packages(),
    classifiers=[
        "Development Status :: 3 - Alpha",
        "Intended Audience :: Developers",
        "Intended Audience :: Education",
        "Intended Audience :: Science/Research",
        "Topic :: Scientific/Engineering",
        "Topic :: Scientific/Engineering :: Mathematics",
        "Topic :: Software Development :: Libraries :: Python Modules",
        "Programming Language :: Python :: 3",
        "Programming Language :: Python :: 3.8",
        "Programming Language :: Python :: 3.9",
        "Programming Language :: Python :: 3.10",
        "Programming Language :: Python :: 3.11",
        "Programming Language :: Python :: 3.12",
        "License :: OSI Approved :: MIT License",
        "Operating System :: OS Independent",
    ],
    python_requires=">=3.8",
    install_requires=[
        "numpy>=1.20.0",
        "scipy>=1.7.0",
    ],
    extras_require={
        "web": [
            "fastapi>=0.100.0",
            "uvicorn[standard]>=0.23.0",
            "jinja2>=3.1.0",
            "python-multipart>=0.0.6",
        ],
        "viz": [
            "matplotlib>=3.5.0",
            "plotly>=5.15.0",
            "seaborn>=0.11.0",
        ],
        "pytorch": [
            "torch>=1.11.0",
        ],
        "dev": [
            "pytest>=7.4.0",
            "pytest-cov>=4.1.0",
            "black>=23.0.0",
            "flake8>=6.0.0",
            "mypy>=1.5.0",
            "sphinx>=7.0.0",
            "sphinx-rtd-theme>=1.3.0",
        ],
        "all": [
            "fastapi>=0.100.0",
            "uvicorn[standard]>=0.23.0",
            "jinja2>=3.1.0",
            "python-multipart>=0.0.6",
            "matplotlib>=3.5.0",
            "plotly>=5.15.0",
            "seaborn>=0.11.0",
            "torch>=1.11.0",
        ],
    },
    entry_points={
        "console_scripts": [
            "fplib-web=fplib.web.main:main",
            "fplib-convert=fplib.cli.convert:main",
            "fplib-analyze=fplib.cli.analyze:main",
        ],
    },
    include_package_data=True,
    package_data={
        "fplib": ["web/templates/*", "web/static/*"],
    },
    zip_safe=False,
    keywords="floating-point, IEEE-754, BF16, FP8, PyTorch, hardware, FPGA, machine-learning",
)