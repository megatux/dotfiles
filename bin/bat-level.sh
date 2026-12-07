#!/bin/bash

upower -i `upower -e ` | grep percentage
