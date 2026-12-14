function [freq,FT] = myFFT(x,y,NFFT,dim,window)
%MYFFT Compute a centered Fourier transform and its frequency axis.
% [freq,FT] = myFFT(x,y)
% [freq,FT] = myFFT(x,y,NFFT)
% [freq,FT] = myFFT(x,y,NFFT,dim)
% [freq,FT] = myFFT(x,y,NFFT,dim,window)
%
% x is a real, finite sample coordinate vector, such as [0 0.001 0.002 0.003] s.
% y is the signal vector or array. Its length along dim must match x.
% NFFT sets the transform length, for example 1024. Use [] for no padding.
% dim sets the transform dimension, for example 2 for row-wise transforms.
% Use [] for the first dimension whose size is not 1.
% window is an EasySpin apowin name, for example 'ham'. The window is applied
% to the original samples before padding or truncation. Use [] to skip it.
%
% freq is a column vector in reciprocal units of x, such as Hz for seconds.
% Its order follows the direction of x.
% FT is the complex transform, shifted only along dim.
%
% Example
%   t = (0:999)/1000;
%   y = cos(2*pi*50*t);
%   [freq,FT] = myFFT(t,y);
%   plot(freq,abs(FT))

narginchk(2,5);
if ~isnumeric(x) || ~isvector(x) || numel(x) < 2 || ~isreal(x) || any(~isfinite(x))
    error('myFFT:InvalidSampleAxis','x must be a real, finite numeric vector with at least two samples.');
end
if nargin < 4 || isempty(dim)
    dim = find(size(y) ~= 1,1);
    if isempty(dim)
        dim = 1;
    end
end
sampleCount = size(y,dim);
if numel(x) ~= sampleCount
    error('myFFT:SampleCountMismatch','The length of x must match the size of y along dim.');
end
if nargin < 3 || isempty(NFFT)
    NFFT = sampleCount;
end

if isinteger(x)
    x = double(x);
end
spacing = diff(x);
dx = double(spacing(1));
if ~isfinite(dx) || dx == 0
    error('myFFT:InvalidSpacing','The first two samples must have a finite, nonzero spacing.');
end
if any(abs(spacing - dx) > 4*eps(max(abs(x))))
    warning('myFFT:NonuniformSampling','x is not uniformly spaced. The frequency axis uses the first sample interval.');
end

if nargin >= 5 && ~isempty(window)
    weights = apowin(window,sampleCount);
    windowShape = ones(1,max(2,dim));
    windowShape(dim) = sampleCount;
    y = y .* reshape(weights,windowShape);
end

FT = fftshift(fft(y,NFFT,dim),dim);
NFFT = double(NFFT);
freq = (-floor(NFFT/2):ceil(NFFT/2)-1).' / NFFT / dx;
end
