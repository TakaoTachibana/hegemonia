using System;

namespace Hegemonia.StateEngine.Buffers;

public sealed class OnlineCsdCalculator {
	private readonly double[] _window;
	private int _head;
	private int _count;
	private double _mean;
	private double _m2;

	public OnlineCsdCalculator(int capacity = 100) {
		_window = new double[capacity];
		_head = 0;
		_count = 0;
		_mean = 0.0;
		_m2 = 0.0;
	}

	public void Push(double value) {
		int capacity = _window.Length;

		if (_count < capacity) {
			_count++;
			_window[_head] = value;
			double delta = value - _mean;
			_mean += delta / _count;
			double delta2 = value - _mean;
			_m2 += delta * delta2;
		} else {
			double oldValue = _window[_head];
			_window[_head] = value;

			double oldDelta = oldValue - _mean;
			_mean += (value - oldValue) / capacity;
			double newDelta = value - _mean;
			_m2 += (value - oldValue) * (oldDelta + newDelta);
		}

		_head = (_head + 1) % capacity;
	}

	public double Variance => _count > 1 ? _m2 / (_count - 1) : 0.0;

	public double AutocorrelationLag1 {
		get {
			if (_count < 3 || Variance <= 1e-6) {
				return 0.0;
			}

			double num = 0.0;
			double den = 0.0;
			int capacity = _window.Length;

			for (int i = 0; i < _count - 1; i++) {
				int idxCurr = (_head - _count + i + capacity) % capacity;
				int idxNext = (idxCurr + 1) % capacity;

				double diffCurr = _window[idxCurr] - _mean;
				double diffNext = _window[idxNext] - _mean;

				num += diffCurr * diffNext;
				den += diffCurr * diffCurr;
			}

			return den > 0 ? num / den : 0.0;
		}
	}
}


