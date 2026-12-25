import torch,numpy as np,pyvista as pv,sys,time
from pathlib import Path
root=next(Path('.').glob('anchored-*'))
sys.path.insert(0,str(root/'src'))
from model import AnchoredBranchedUPT
from drivaerml_dataset import DrivAerMLStats as stats
torch.manual_seed(42)
net=AnchoredBranchedUPT().cuda().eval()
print(net.load_state_dict(torch.load(root/'ab.th',weights_only=True,map_location='cpu')['state_dict']))
import torch_geometric,torch_scatter
radius_cpu=torch_geometric.nn.pool.radius
def radius(x,y,**kw):
 assert kw['batch_x'] is None
 return radius_cpu(x.cpu(),y.cpu(),**kw).to(x.device)
torch_geometric.nn.pool.radius=radius
def segment(src,indptr,reduce):
 assert reduce=='mean'
 return torch.segment_reduce(src,reduce='mean',offsets=indptr)
torch_scatter.segment_csr=segment
m=pv.read('run_197/boundary_197.vtp')
idx=np.sort(np.random.default_rng(42).choice(m.n_cells,60000,replace=False))
xyz=m.cell_centers().points
def norm(x):return ((torch.as_tensor(x,dtype=torch.float32)+40)/120*1000).cuda()
g=np.random.default_rng(43).choice(len(xyz),81920,replace=False)
vol=torch.load('run_197/volume_cell_position.pt',weights_only=True,map_location='cpu')
v=norm(vol[torch.randperm(len(vol))[:16385]])
args=dict(geometry_position=norm(xyz[g[:65536]]),geometry_supernode_idx=torch.randperm(65536,device='cuda')[:16384],geometry_batch_idx=None,surface_anchor_position=norm(xyz[g[65536:]])[None],volume_anchor_position=v[:16384][None],volume_query_position=v[16384:][None],surface_query_position=norm(xyz[idx])[None])
torch.cuda.synchronize();t=time.perf_counter()
with torch.no_grad(),torch.autocast('cuda',dtype=torch.float16):out=net(**args)
torch.cuda.synchronize();elapsed=time.perf_counter()-t
def decode(k):return out['surface_query_'+k].float().cpu().numpy()*np.array(getattr(stats,'surface_'+k+'_std'))+np.array(getattr(stats,'surface_'+k+'_mean'))
p=decode('pressure').ravel();w=decode('wallshearstress')
assert np.isfinite(p).all() and np.isfinite(w).all()
print('AB-UPT',elapsed,np.linalg.norm(p-m['pMeanTrim'][idx])/np.linalg.norm(m['pMeanTrim'][idx]))
np.savez('run_197/abupt.npz',xyz=xyz[idx],p=p,w=w,seconds=elapsed)
