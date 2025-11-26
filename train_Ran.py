import megnet
from megnet.callbacks import ReduceLRUponNan, ManualStop
from megnet.data.crystal import CrystalGraph
from megnet.data.graph import GraphBatchDistanceConvert, GaussianDistance
from megnet.models import MEGNetModel
import numpy as np

import tensorflow as tf
tf.compat.v1.disable_eager_execution()


gpus = tf.config.experimental.list_physical_devices('GPU')
for gpu in gpus:
  tf.config.experimental.set_memory_growth(gpu, True)


"""
ALL_FIDELITIES = ['pbe','pbe1','mbj', 'gllb-sc', 'hse','gw','exp']
TRAIN_FIDELITIES= ['mbj', 'gllb-sc', 'hse', 'gw','exp']
VAL_FIDELITIES = ['mbj','gllb-sc', 'hse', 'gw','exp']
TEST_FIDELITIES= ['mbj', 'gllb-sc', 'hse', 'gw','exp']
"""
EPOCHS = 500

SEED = 11742
crystal_graph = CrystalGraph(
        bond_converter=GaussianDistance(centers=np.linspace(0, 6, 100),
                                        width=0.5),
        cutoff=5.0)

#loss = tf.keras.losses.SparseCategoricalCrossentropy()
#loss = "sparse_categorical_crossentropy"

model = MEGNetModel(nfeat_edge=100, nfeat_global=None, ngvocal=1,
                    global_embedding_dim=16, ntarget=24, nblocks=3, nvocal=95,
                    npass=2, graph_converter=crystal_graph, lr=1e-3)



import pickle
with open('QM9_targets_latest.pickle', 'rb') as f:
  data = pickle.load(f)



import numpy as np
from pymatgen.core import Structure
import pandas as pd


#model.load_weights('val_mae_00170_2.056482.hdf5')

callbacks = [ReduceLRUponNan(patience=500), ManualStop()]
"""
model.train_from_graphs(data["train"]["graphs"], data["train"]["targets"] , data["val"]["graphs"], data["val"]["targets"],batch_size=256,lr_scaling_factor=0.8,
                        epochs=EPOCHS, verbose=1, initial_epoch=0, callbacks=callbacks)
"""
model.train_from_graphs(data["train"]["graphs"], data["train"]["targets"] , data["val"]["graphs"], data["val"]["targets"],
                        epochs=EPOCHS, verbose=1, initial_epoch=0, callbacks=callbacks)
model.save_weights('FINAL_multi_latest_500.hdf5')
"""
EPOCHS =50
for i in range(10):
    model.load_weights('weights/FINAL_Ran_homo_'+str(500+50*i)+'.hdf5')
    callbacks = [ReduceLRUponNan(patience=500), ManualStop()]
    model.train_from_graphs(data["train"]["graphs"], data["train"]["targets"], data["val"]["graphs"], data["val"]["targets"],
                        epochs=EPOCHS, verbose=2, initial_epoch=0, callbacks=callbacks)

    model.save_weights('weights/FINAL_Ran_homo_'+str(500+50*(i+1))+'.hdf5')
"""
