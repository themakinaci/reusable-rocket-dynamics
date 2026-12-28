
/* Dairesel silindir etrafinda iki boyutlu, sikistirilamaz, laminer akis.
   Vortisite-akim fonksiyonu; xi = ln(r/R) yonunde ikinci mertebe sonlu fark, theta yonunde Fourier serisi.
   Zaman: BDF2, tasinim acik (ikinci mertebe dis deger), yayilim ortuk.
   Boyutsuz: D = 1, U = 1, nu = 1/Re.
   Kullanim: ./cylinder Re Ntheta Nxi Rdis dt Tson bozma cikti.csv [eksen.csv]
   Ntheta 2 nin kuvveti olmali.                                                       */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <complex.h>
typedef double complex cd;
static int N,LG; static cd *tw; static int *rv;
static void fft_kur(int n){ N=n; LG=0; while((1<<LG)<n) LG++; tw=malloc(sizeof(cd)*n/2); rv=malloc(sizeof(int)*n);
  for(int i=0;i<n/2;i++) tw[i]=cexp(-2*M_PI*I*i/n);
  for(int i=0;i<n;i++){int r=0; for(int b=0;b<LG;b++) if(i>>b&1) r|=1<<(LG-1-b); rv[i]=r;} }
static void fft(cd*a,int yon){ for(int i=0;i<N;i++) if(i<rv[i]){cd t=a[i];a[i]=a[rv[i]];a[rv[i]]=t;}
  for(int s=2;s<=N;s<<=1){int h=s/2,st=N/s; for(int i=0;i<N;i+=s) for(int j=0;j<h;j++){
      cd w=yon>0?tw[j*st]:conj(tw[j*st]); cd u=a[i+j],v=a[i+j+h]*w; a[i+j]=u+v; a[i+j+h]=u-v; } } }
int main(int c,char**v){
  if(c<9){fprintf(stderr,"Re Ntheta Nxi Rdis dt Tson bozma cikti\n");return 1;}
  double Re=atof(v[1]); int nt=atoi(v[2]), nx=atoi(v[3]); double Rd=atof(v[4]),dt=atof(v[5]),Ts=atof(v[6]),boz=atof(v[7]);
  double R=0.5,nu=1/Re,h=log(Rd/R)/nx; int M=nt/3, m=nx+1; fft_kur(nt);
  double *r2=malloc(8*m),*ex=malloc(8*m); for(int j=0;j<m;j++){double r=R*exp(j*h); r2[j]=r*r;}
  /* sonum tabakasi: r > 0.5 Rdis'ta vortisite yumusakca sondurulur (dis sinirdan yansimayi onler) */
  double *sg=malloc(8*m); for(int j=0;j<m;j++){ double r=sqrt(r2[j]),q=(r/Rd-0.5)/0.5; sg[j]=q>0?0.5*q*q*(3-2*q):0; }
  size_t S=sizeof(cd)*m*(M+1);
  cd *w=calloc(1,S),*w1=calloc(1,S),*n0=calloc(1,S),*n1=calloc(1,S),*ps=calloc(1,S),*dp=calloc(1,S),*yn=calloc(1,S);
#define A(q,j,k) q[(size_t)(j)*(M+1)+(k)]
  /* ortuk islec: (a r^2/dt + nu k^2) w - nu w'' = sag ; a = 1.5 (ilk adim 1) */
  double *cp=malloc(8*m*(M+1)),*de=malloc(8*m*(M+1)),*H=malloc(8*m*(M+1)),*Hq=malloc(8*(M+1));
  cd ci=0.5*R/I;                       /* serbest akim: psi = U r sin(theta) */
  long ns=lround(Ts/dt);
  FILE*f=fopen(v[8],"w"); fprintf(f,"t,Cd_basinc,Cd_surtunme,Cl\n"); int her=(int)lround(0.05/dt); if(her<1)her=1;
  /* k>0 icin baslangic: vortisite yok, yalniz istege bagli kucuk asimetri */
  if(boz!=0) for(int j=1;j<m;j++){double r=sqrt(r2[j]); double g=boz*exp(-pow((r-1.0)/0.2,2)); A(w,j,1)=g*0.5; A(w,j,2)=g*0.25;}
  memcpy(w1,w,S);
  cd *b1=malloc(sizeof(cd)*nt),*b2=malloc(sizeof(cd)*nt);
  double al=0; 
  for(long s=0;s<=ns;s++){
    double a=(s<=1)?1.0:1.5;
    if(a!=al){ al=a; /* uclu kosegen carpanlari ve duvar etki cozumu */
      for(int k=0;k<=M;k++){ double od=-nu/(h*h);
        for(int j=0;j<m;j++){ double d=a*r2[j]/dt+sg[j]*r2[j]+nu*k*(double)k+2*nu/(h*h), lo=od, up=od;
          if(j==0){ if(k==0){up=2*od;} else {d=1;up=0;} lo=0; }
          if(j==nx){ lo=2*od; up=0; }
          double den=d-(j?lo*cp[(size_t)(j-1)*(M+1)+k]:0); de[(size_t)j*(M+1)+k]=1/den; cp[(size_t)j*(M+1)+k]=up/den; }
        double *H0=ex; /* birim duvar vortisitesi cozumu */
        double y=0; for(int j=0;j<m;j++){ double lo=(j==0)?0:(j==nx?2*od:od), rh=(j==0)?1:0; y=(rh-lo*y)*de[(size_t)j*(M+1)+k]; H0[j]=y; }
        for(int j=nx-1;j>=0;j--) H0[j]-=cp[(size_t)j*(M+1)+k]*H0[j+1];
        double q=0,e=1,ed=exp(-k*h); for(int j=0;j<m;j++){ q+=((j==0||j==nx)?.5:1)*h*r2[j]*H0[j]*e; e*=ed; H[(size_t)j*(M+1)+k]=H0[j]; } Hq[k]=q; } }
    if(s>0){ /* yeni w */
      for(int j=0;j<m;j++) for(int k=0;k<=M;k++){ cd g;
          if(a==1.0) g=r2[j]*A(w,j,k)/dt-A(n0,j,k);
          else g=r2[j]*(2*A(w,j,k)-0.5*A(w1,j,k))/dt-2*A(n0,j,k)+A(n1,j,k);
          if(j==0&&k>0) g=0;
          A(yn,j,k)=g; }
      double od=-nu/(h*h);
      for(int k=0;k<=M;k++) A(yn,0,k)*=de[k];
      for(int j=1;j<m;j++){double lo=(j==nx)?2*od:od; for(int k=0;k<=M;k++) A(yn,j,k)=(A(yn,j,k)-lo*A(yn,j-1,k))*de[(size_t)j*(M+1)+k];}
      for(int j=nx-1;j>=0;j--) for(int k=0;k<=M;k++) A(yn,j,k)-=cp[(size_t)j*(M+1)+k]*A(yn,j+1,k);
      /* kaymama kosulu: int r^2 w e^{-k xi} dxi = -2 c delta_k1 */
      for(int k=1;k<=M;k++){ cd q=0; double e=1,ed=exp(-k*h); for(int j=0;j<m;j++){q+=((j==0||j==nx)?.5:1)*h*r2[j]*A(yn,j,k)*e; e*=ed;}
        cd hed=(k==1)?-2*ci:0, al2=(hed-q)/Hq[k]; for(int j=0;j<m;j++) A(yn,j,k)+=al2*H[(size_t)j*(M+1)+k]; }
      cd*t=w1; w1=w; w=yn; yn=t; t=n1; n1=n0; n0=t;
    }
    /* akim fonksiyonu ve turevi */
    memset(ps,0,S); memset(dp,0,S);
    { cd I0=0; for(int j=1;j<m;j++){ I0+=.5*h*(r2[j]*A(w,j,0)+r2[j-1]*A(w,j-1,0)); A(dp,j,0)=-I0; } }
    for(int k=1;k<=M;k++){ double ed=exp(-k*h); cd P=0,Q=0;
      A(ps,nx,k)=0; for(int j=nx-1;j>=0;j--){ Q=ed*Q+.5*h*(r2[j]*A(w,j,k)+ed*r2[j+1]*A(w,j+1,k)); A(ps,j,k)=Q; A(dp,j,k)=Q; }
      cd c0=(k==1)?ci:0, B=-(A(ps,0,k)/(2*k)+c0); double e=1,g=1;
      for(int j=0;j<m;j++){ if(j) P=ed*P+.5*h*(r2[j]*A(w,j,k)+ed*r2[j-1]*A(w,j-1,k));
        cd q=A(ps,j,k); A(ps,j,k)=(P+q)/(2*k)+B*e+c0*g; A(dp,j,k)=(q-P)/2-k*B*e+c0*g; e*=ed; if(k==1) g=exp((j+1)*h); } }
    /* tasinim: psi_theta w_xi - psi_xi w_theta */
    memset(n0,0,S);
    for(int j=1;j<m;j++){ memset(b1,0,sizeof(cd)*nt); memset(b2,0,sizeof(cd)*nt);
      for(int k=0;k<=M;k++){ cd wx=(j<nx)?(A(w,j+1,k)-A(w,j-1,k))/(2*h):(3*A(w,j,k)-4*A(w,j-1,k)+A(w,j-2,k))/(2*h);
        cd pt=I*k*A(ps,j,k), wt=I*k*A(w,j,k), px=A(dp,j,k);
        if(k==0){ b1[0]=creal(pt)+I*creal(wx); b2[0]=creal(px)+I*creal(wt);} 
        else { b1[k]=pt+I*wx; b1[nt-k]=conj(pt)+I*conj(wx); b2[k]=px+I*wt; b2[nt-k]=conj(px)+I*conj(wt);} }
      fft(b1,-1); fft(b2,-1);
      for(int i=0;i<nt;i++) b1[i]=creal(b1[i])*cimag(b1[i])-creal(b2[i])*cimag(b2[i]);
      fft(b1,1); for(int k=0;k<=M;k++) A(n0,j,k)=b1[k]/nt; }
    if(s%her==0){ /* kuvvet: duvar vortisitesi ve normal turevi */
      cd w0=A(w,0,1), wx=(-11*w0+18*A(w,1,1)-9*A(w,2,1)+2*A(w,3,1))/(6*h);
      /* int f sin = -2 pi Im(f1), int f cos = 2 pi Re(f1) */
      double Cp=2*R*nu*(-2*M_PI*cimag(wx)), Cf=-2*R*nu*(-2*M_PI*cimag(w0)), Cl=2*R*nu*2*M_PI*(creal(w0)-creal(wx));
      fprintf(f,"%.6f,%.9g,%.9g,%.9g\n",s*dt,Cp,Cf,Cl);
      if(!isfinite(Cp)){fprintf(stderr,"iraksadi t=%g\n",s*dt);return 2;} }
  }
  fclose(f);
  if(c>9){ /* arka eksen hizi: u_r(r,0) = psi_theta / r  */
    f=fopen(v[9],"w"); fprintf(f,"r,u_eksen\n"); for(int j=0;j<m;j++){double u=0; for(int k=1;k<=M;k++) u+=2*creal(I*k*A(ps,j,k)); double r=sqrt(r2[j]); fprintf(f,"%.9g,%.9g\n",r,u/r);} fclose(f); }
  return 0; }
