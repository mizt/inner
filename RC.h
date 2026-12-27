class RC {
	
	public:
	
		std::vector<unsigned int> N;
		std::vector<simd::float4x4> M;
		std::vector<simd::quatf> Q;
		std::vector<simd::float3> T;
		std::vector<float> F;
		std::vector<simd::float2> C;
	
	private:
	
		unsigned u32Value(NSArray *arr, unsigned int index) {
			return (unsigned int)[arr[index] intValue];
		}
		
		float floatValue(NSArray *arr, unsigned int index) {
			return [arr[index] floatValue];
		}
		
		simd::float2 float2Value(NSArray *arr, unsigned int index) {
			return simd::float2{[arr[index][0] floatValue],[arr[index][1] floatValue]};
		}
		
		simd::float3 float3Value(NSArray *arr, unsigned int index) {
			return simd::float3{[arr[index][0] floatValue],[arr[index][1] floatValue],[arr[index][2] floatValue]};
		}
		
		simd::quatf quatfValue(NSArray *arr, unsigned int index) {
			return simd::quatf{[arr[index][0] floatValue],[arr[index][1] floatValue],[arr[index][2] floatValue],[arr[index][3] floatValue]};
		}
		
		simd::float4x4 float4x4Value(NSArray *arr, unsigned int index) {
			return simd::float4x4{
				simd::float4{[arr[index][0] floatValue],[arr[index][1] floatValue],[arr[index][2] floatValue],[arr[index][3] floatValue]},
				simd::float4{[arr[index][4] floatValue],[arr[index][5] floatValue],[arr[index][6] floatValue],[arr[index][7] floatValue]},
				simd::float4{[arr[index][8] floatValue],[arr[index][9] floatValue],[arr[index][10] floatValue],[arr[index][11] floatValue]},
				simd::float4{[arr[index][12] floatValue],[arr[index][13] floatValue],[arr[index][14] floatValue],[arr[index][15] floatValue]},
			};
		}
		
	public:
	
		RC(NSString *path) {
			
			NSString *json = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil];
			
			NSMutableDictionary *settings = [[NSMutableDictionary alloc] init];
			settings = [NSJSONSerialization JSONObjectWithData:[json dataUsingEncoding:NSUTF8StringEncoding] options:NSJSONReadingMutableContainers error:nil];
			
			NSArray *_N = settings[@"N"];
						
			if(_N&&_N.count>0) {
				
				for(int n=0; n<_N.count; n++) {
					
					N.push_back(u32Value(_N,n));
					M.push_back(float4x4Value(settings[@"M"],n));
					Q.push_back(quatfValue(settings[@"Q"],n));
					T.push_back(float3Value(settings[@"T"],n));
					F.push_back(floatValue(settings[@"F"],n));
					C.push_back(float2Value(settings[@"C"],n));
				}
			}
			else {
				
				NSArray *_M = settings[@"M"];
				
				for(int n=0; n<_M.count; n++) {
					
					M.push_back(float4x4Value(settings[@"M"],n));
					Q.push_back(quatfValue(settings[@"Q"],n));
					T.push_back(float3Value(settings[@"T"],n));
					F.push_back(floatValue(settings[@"F"],n));
					C.push_back(float2Value(settings[@"C"],n));
				}			}
		}
	
		~RC() {
			N.clear();
			M.clear();
			Q.clear();
			T.clear();
			F.clear();
			C.clear();
		}
};