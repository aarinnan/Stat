function c_corr = correctedcorr( x, xid, y, yid)
%c_corr = correctedcorr( x, xid, y, yid)
% Estimates the corrected correlation coefficient from two vectors with
%different number of replicate runs between them
%
%INPUT:
% x    A vector with measurements for a vector 'x'
% xid  A vector with sample numbers/ names for 'x'
% y    A vector with measurements for a vector 'y'
% yid  A vector with sample numbers/ names for 'y'
%
%OUTPUT:
% c_corr  Two numbers, the correlation based on the average of the two
%          data, and the corrected correlation taking into account the
%          uncertainties of the replicates of the two vectors

% AAR 231124

%Based on the following article: Per Bruun Brockhoff (2001): Sensory
% profile average data: combining mixed model ANOVA with measurement error
% methodology, Food Quality and Preference 12, 413?426

[ ym, yr] = repmean( y, yid);
[ xm, xr] = repmean( x, xid);

xmean = mean( x);
ymean = mean( y);

%Total SSQ
ssq( 1, 1) = sum( cen_std( x).^2);
ssq( 2, 1) = sum( cen_std( y).^2);

%SSQ of treatment
ssq( 1, 2) = sum( cen_std( xr, xmean).^2);
ssq( 2, 2) = sum( cen_std( yr, ymean).^2);
%SSQ of the error
ssq( :, 3) = ssq( :, 1) - ssq( :, 2);

%Degrees-of-freedom
dof = [ length( x) - 1 length( xm) - 1; length( y) - 1 length( ym) - 1];
%The d.o.f. of the error equals the d.o.f. of the total, minus the d.o.f.
%of the treatment
dof( :, 3) = dof( :, 1) - dof( :, 2);

%The starting correlation coefficient
c = ( sum( cen_std( ym) .* cen_std( xm)))/ sqrt( sum( cen_std( xm).^2) * sum( cen_std( ym).^2));

%The corrected correlation coefficient
if any( ssq( :, 2) - ssq( :, 3) < 0)
    %The error is too large
    c(2) = c(1);
else
    %The MSQ values
    msq = ssq ./ dof;
    
    %Number of replicates
    m = ( dof( :, 1) + 1)./ ( dof( :, 2) + 1);
    
    %The corrected variance of X and Y
    temp = ssq./ dof( :, 2);
    stdp = ( temp( :, 2) - temp( :, 3)) ./ m;
    c(2) = ( sum( cen_std( xm) .* cen_std( ym))/ ( length( ym) - 1))/ ( sqrt( prod( stdp)));%std_pX) * sqrt( std_pY));
end
%The maximum correlation
F = [ ssq( 1, 2)/ ssq( 1, 3) ssq( 2, 2)/ ssq( 2, 3)];
F( F < 1) = 1;
%
cmax = 1 - F.^(-1);
cmax( end + 1) = prod( sqrt( cmax));
if c(2) > cmax( end)
    c(2) = cmax( end);
end

c_corr = [ c cmax( end)];
% 
% std_eX = msqX(3);
% SSx = sum( cen_std( xm).^2);
% 
% 
% c = ( sum( cen_std( ym) .* cen_std( xm)))/ sqrt( sum( cen_std( xm).^2) * sum( cen_std( ym).^2));
% MSpX = sum( cen_std( xr).^2)/ ( size( ym, 1) - 1);
% MSpY = sum( cen_std( yr).^2)/ ( size( ym, 1) - 1);
% % c(2) = ( sum( cen_std( ym) .* cen_std( xm))/ ( size( ym, 1) - 1))/ sqrt( MSpX/4 * MSpY/3);
% 
% MSeX = sum( ( x - xr).^2) / ( size( xm, 1) - 1);
% MSeY = sum( ( y - yr).^2)/ ( size( ym, 1) - 1);
% 
% if MSeY > MSpY
%     MSeY = MSpY;
% end
% if MSeX > MSpX
%     MSeX = MSpX;
% end
% 
% std_eX = MSeX;
% std_eY = MSeY;
% std_pX = ( MSpX - MSeX)/ mX;
% std_pY = ( MSpY - MSeY)/ mY;
% 
% % c(3) = ( sum( cen_std( xm) .* cen_std( ym))/ ( size( ym, 1) - 1))/ sqrt( ( std_pX + std_eX/4) * ( std_pY + std_eY/ 3));
% c(4) = ( sum( cen_std( xm) .* cen_std( ym))/ ( size( ym, 1) - 1))/ ( sqrt( std_pX) * sqrt( std_pY));
% 
% F = [ MSpX/ MSeX MSpY/ MSeY];
% F( F < 1) = 1;
% 
% cmax = [ 1 - F.^(-1)];
% cmax( end + 1) = prod( sqrt( cmax));
% 
% c_corr = c( [1 end]);
% 
% c(5) = c(1)/ cmax( end);
% 
