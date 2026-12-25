from glob import glob
from setuptools import setup

name = 'carla_bringup'
setup(
    name=name, version='0.1.0', packages=[name],
    data_files=[
        ('share/ament_index/resource_index/packages', ['resource/' + name]),
        ('share/' + name, ['package.xml']),
        ('share/' + name + '/launch', glob('launch/*.py')),
        ('share/' + name + '/config', glob('config/*')),
    ],
    install_requires=['setuptools'], zip_safe=True,
    maintainer='ACAV team', maintainer_email='team@acav.local', license='MIT',
    description='Connection to CARLA: launch file, our car and its sensors, lane info',
    entry_points={'console_scripts': ['carla_adapter = carla_bringup.carla_adapter:main']},
)
