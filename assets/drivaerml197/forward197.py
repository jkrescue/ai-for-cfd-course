import numpy as np, pyvista as pv, torch,time,json,traceback,random
from pathlib import Path
import physicsnemo.cfd.evaluation.models.wrappers
from physicsnemo.cfd.evaluation.models.model_registry import get_model_wrapper
from physicsnemo.cfd.evaluation.datasets.schema import CanonicalCase
p=Path('run_197/sample.vtp')
if not p.exists():
 m=pv.read('run_197/boundary_197.vtp')
 idx=np.sort(np.random.default_rng(42).choice(m.n_cells,60000,replace=False))
 mesh=m.extract_cells(idx).extract_surface();mesh.cell_data["source_id"]=idx
 del m
 mesh.save(p)
else: mesh=pv.read(p)
print(mesh.cell_data)
truth=[mesh.cell_data[k].copy() for k in ('pMeanTrim','wallShearStressMeanTrim')]
area=mesh.compute_cell_sizes().cell_data['Area']
xyz=mesh.cell_centers().points
np.savez('run_197/reference.npz',xyz=xyz,area=area,p=truth[0],w=truth[1],ids=mesh.cell_data["source_id"])
mesh.clear_data()
mesh.save('run_197/input.vtp')
case=CanonicalCase(case_id='run_197',mesh_path='/work/run_197/input.vtp',mesh_type='cell',inference_domain='surface',reference_geometry=mesh)
for name in ['transolver','geotransolver']:
 try:
  torch.manual_seed(42);np.random.seed(42);random.seed(42)
  root=Path(name+'_drivaerml_surface_checkpoint')
  wrapper=get_model_wrapper(name+'_surface')()
  wrapper.load(checkpoint_path=str(next(root.glob('*.mdlus'))),stats_path=str(root/'global_stats.json'),device='cuda:0',inference_domain='surface',batch_resolution=60000,geometry_sampling=300000,cuda_bf16_autocast=True)
  print(name,'loaded')
  data=wrapper.prepare_inputs(case)
  torch.cuda.synchronize();t=time.perf_counter()
  raw=wrapper.predict(data)
  torch.cuda.synchronize();elapsed=time.perf_counter()-t
  out=wrapper.decode_outputs(raw,case,data)
  pred=[np.asarray(out[k]).reshape(y.shape) for k,y in zip(['pressure','shear_stress'],truth)]
  assert all(np.isfinite(x).all() for x in pred)
  np.savez("run_197/"+name+'.npz',p=pred[0],w=pred[1],seconds=elapsed)
  print(name,elapsed,[np.linalg.norm(x-y)/np.linalg.norm(y) for x,y in zip(pred,truth)])
 except Exception:traceback.print_exc()
