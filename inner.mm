#import <Foundation/Foundation.h>
#import <simd/simd.h>
#import <vector>
#import <map>
#import "./RC.h"

int main(int argc, char *argv[]) {
	@autoreleasepool {
		
		const float epsilon = 1.f/1000.f;

		RC *rc = new RC(@"./RC.json");
		
		simd::float2 p[4] = {
			simd::float2{0.f,0.f},
			simd::float2{3840.f,0.f},
			simd::float2{3840.f,2160.f},
			simd::float2{0.f,2160.f},
		};
		
		float L = 10.0; 
		
		int NUM = 4*(int)rc->N.size();
		
		simd::float3 *vertex = new simd::float3[NUM];
		simd::float3 *normal = new simd::float3[NUM];
		
		for(int n=0; n<rc->N.size(); n++) {
				
			const simd::quatf Q = rc->Q[n];
			simd::float3 T = rc->T[n];
			const float F = rc->F[n];
			const simd::float2 C = rc->C[n];
					
			NSMutableString *frustum = [NSMutableString stringWithString:@""];
			[frustum appendString:[NSString stringWithFormat:@"v %0.4f %0.4f %0.4f\n",T.x,T.y,T.z]];
			
			for(int i=0; i<4; i++) {
				
				simd::float3 xyz = (Q*simd::float3{
					+((p[i].x-0.5f)-(C.x))*(L/F),
					-((p[i].y-0.5f)-(C.y))*(L/F),
					-L
				}).xyz + T;
				
				[frustum appendString:[NSString stringWithFormat:@"v %f %f %f\n",xyz.x,xyz.y,xyz.z]];

				vertex[n*4+i] = xyz;
			}
			
			for(int i=0; i<4; i++) {
				normal[4*n+i]  = simd::normalize(simd::cross(vertex[4*n+(i+1)%4]-T,vertex[4*n+i]-T));
			}
			
			[frustum appendString:[NSString stringWithFormat:@"f %d %d %d\n",1,3,2]];
			[frustum appendString:[NSString stringWithFormat:@"f %d %d %d\n",1,4,3]];
			[frustum appendString:[NSString stringWithFormat:@"f %d %d %d\n",1,5,4]];
			[frustum appendString:[NSString stringWithFormat:@"f %d %d %d\n",1,2,5]];
			
			[frustum writeToFile:[NSString stringWithFormat:@"./frustum(%d).obj",rc->N[n]] atomically:YES encoding:NSUTF8StringEncoding error:nil];
		}
		
		std::vector<simd::float3> v;
		std::vector<simd::uint3> f;
		
		NSString *mesh = [NSString stringWithContentsOfFile:@"split.obj" encoding:NSUTF8StringEncoding error:nil];
		NSArray *lines = [mesh componentsSeparatedByCharactersInSet: [NSCharacterSet newlineCharacterSet]];
		NSCharacterSet *whitespaces = [NSCharacterSet whitespaceCharacterSet];
		
		if(lines.count>0) {
			int err = 0;
			for(int k=0; k<lines.count; k++) {
				NSArray *arr = [lines[k] componentsSeparatedByCharactersInSet:whitespaces];
				if([arr count]>0) {
					if([arr[0] isEqualToString:@"v"]) {
						if([arr count]>=4) {
							
							v.push_back(simd::float3{
								[arr[1] floatValue],
								[arr[2] floatValue],
								[arr[3] floatValue]
							});
						}
					}
					else if([arr[0] isEqualToString:@"f"]) {
						if([arr count]==4) {
							
							NSArray *a = [arr[1] componentsSeparatedByString:@"/"];
							NSArray *b = [arr[2] componentsSeparatedByString:@"/"];
							NSArray *c = [arr[3] componentsSeparatedByString:@"/"];
							
							f.push_back(simd::uint3{
								(unsigned int)[a[0] intValue]-1,
								(unsigned int)[b[0] intValue]-1,
								(unsigned int)[c[0] intValue]-1
							});
						}
					}
				}
			}
		}
		
		std::map<int,bool> inner;
		
		for(int n=0; n<v.size(); n++) {
			
			bool remove = true;
			
			for(int t=0; t<rc->N.size(); t++) {
				
				int cnt = 0;
				
				for(int i=0; i<4; i++) {
					if(simd::dot(v[n]-(rc->T[t]),normal[t*4+i])<=epsilon) {
						cnt++;
					}
				}
				
				if(cnt==4) {
					remove = false;
					break;
				}
			}
			
			if(remove==false) {
				inner[n] = true; 
			}
		}
		
		NSMutableString *_inner = [NSMutableString stringWithString:@""];
		NSMutableString *_outer = [NSMutableString stringWithString:@""];

		for(unsigned int n=0; n<v.size(); n++) {
			[_inner appendString:[NSString stringWithFormat:@"v %0.4f %0.4f %0.4f\n",
				v[n].x,v[n].y,v[n].z
			]];
			
			[_outer appendString:[NSString stringWithFormat:@"v %0.4f %0.4f %0.4f\n",
				v[n].x,v[n].y,v[n].z
			]];
		}
		
		for(unsigned int n=0; n<f.size(); n++) {
			
			if(inner.contains(f[n].x)&&inner.contains(f[n].y)&&inner.contains(f[n].z)) {
				
				[_inner appendString:[NSString stringWithFormat:@"f %d %d %d\n",f[n].x+1,f[n].y+1,f[n].z+1]];
			}
			else {
				[_outer appendString:[NSString stringWithFormat:@"f %d %d %d\n",f[n].x+1,f[n].y+1,f[n].z+1]];

			}
		}
		
		[_inner writeToFile:@"./inner.obj" atomically:YES encoding:NSUTF8StringEncoding error:nil];
		[_outer writeToFile:@"./outer.obj" atomically:YES encoding:NSUTF8StringEncoding error:nil];

		v.clear();
		f.clear();

		inner.clear();
		
		if(vertex) delete[] vertex;
		if(normal) delete[] normal;

		if(rc) delete rc;
	}
}