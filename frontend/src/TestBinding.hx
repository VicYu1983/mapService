import haxe.ui.containers.VBox;
import haxe.ui.containers.Box;

@:build(haxe.ui.ComponentBuilder.build("assets/test-binding-view.xml"))
class TestBinding extends VBox {


    var datas = [];

    public function new() {
        super();

        // tv_layerList.dataSource.data

        // for (i in 0...100){
        //     trace(i);

        //     datas.push({
        //         visible:false, 
        //         name:"name_" + i,
        //         count:0,
        //         decribe:""
        //     });
        // }

        // tv_layerList.dataSource.data = datas;

        var id = 0;

        btn_A.onClick = (e) -> {
            datas = [];

            for (i in 0...400){
                datas.push({
                    visible:false, 
                    name:"name_" + id,
                    count:0,
                    decribe:""
                });

                id++;
            }
    
            tv_layerList.dataSource.data = datas;
            
        };

        btn_B.onClick = (e) -> {

            datas = [];

            for (i in 0...400){
                datas.push({
                    visible:false, 
                    name:"name_" + id * 5,
                    count:0,
                    decribe:""
                });

                id++;
            }
    
            tv_layerList.dataSource.data = datas;

            // tv_layerList.dataSource.add({
            //     visible:false, 
            //         name:"name_",
            //         count:0,
            //         decribe:""
            // });
        }
    }


}