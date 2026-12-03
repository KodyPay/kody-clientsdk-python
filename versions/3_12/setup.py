from setuptools import setup, find_packages

# Written by scripts/package.sh: the versions the code was generated with (buf.gen.yaml).
from kody_clientsdk_python import __version__ as version, __protobuf_version__, __grpcio_version__
setup(
    name="kody_clientsdk_python",
    version=version,
    description='Kody API client',
    long_description=open('README.md').read(),
    author='Kody Tech Team',
    author_email='tech@kody.com',
    url='https://github.com/KodyPay/kody-clientsdk-python',
    license='MIT',
    requires_python='>=3.12',
    packages=find_packages(),
    # Lower bounds = the versions the code is generated with (the generated modules check them at import).
    # Ranges, not exact pins: customers can take the grpcio / protobuf security fixes without a new SDK release.
    install_requires=[
        f'grpcio>={__grpcio_version__},<{int(__grpcio_version__.split(".")[0]) + 1}',
        f'protobuf>={__protobuf_version__},<{int(__protobuf_version__.split(".")[0]) + 1}',
    ],
)
