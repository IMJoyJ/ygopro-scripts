--神々の黄昏
-- 效果：
-- 选择自己场上表侧表示存在的1只名字带有「极神」的怪兽发动。选择的怪兽的控制权转移给对方。下次的对方的结束阶段时，选择的怪兽破坏，对方场上存在的卡全部从游戏中除外。
function c91148083.initial_effect(c)
	-- 选择自己场上表侧表示存在的1只名字带有「极神」的怪兽发动。选择的怪兽的控制权转移给对方。【缺陷/YGO402】效果e1未调用SetCategory，漏写了CATEGORY_CONTROL，尽管target第21行已调用SetOperationInfo(0,CATEGORY_CONTROL,...)且operation第25行直接执行Duel.GetControl(tc,1-tp)；影响：依赖Effect.IsHasCategory(CATEGORY_CONTROL)的判定与AI识别会遗漏控制权转移类别；应在initial_effect中补上e1:SetCategory(CATEGORY_CONTROL)。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c91148083.target)
	e1:SetOperation(c91148083.operation)
	c:RegisterEffect(e1)
end
-- 定义对象怪兽过滤函数：必须是表侧表示的「极神」字段(0x4b)怪兽且控制权可以改变。
function c91148083.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x4b) and c:IsControlerCanBeChanged()
end
-- 效果e1的Target函数：校验转移对象合法性，检查自己怪兽区域是否存在满足filter的「极神」怪兽，选择1只作为对象并登记转移控制权操作信息。
function c91148083.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c91148083.filter(chkc) end
	-- 在chk==0时检查tp怪兽区域是否存在至少1只满足filter条件且可成为对象的「极神」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c91148083.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向操作玩家tp发送提示消息，提示其选择要改变控制权的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让玩家tp从自己怪兽区域选择1只满足filter条件的「极神」怪兽作为对象。
	local g=Duel.SelectTarget(tp,c91148083.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记当前连锁的控制权变更操作信息，标明对象为选中的1只怪兽g。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
end
-- 效果e1的Operation函数：确认对象仍为表侧表示且与效果关联后，将其控制权转移给对方；转移成功则给该怪兽打上标记，并注册在下次对方结束阶段破坏该怪兽并除外对方场上全部卡片的持续效果。
function c91148083.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 处理时确认对象仍表侧表示且与效果关联，然后将控制权转移给对方(1-tp)。【缺陷/YGO402】本行在发动型效果e1的Operation中直接调用了Duel.GetControl转移控制权，但e1(第5-11行)完全未设置SetCategory（缺少CATEGORY_CONTROL），与target第21行已登记SetOperationInfo(0,CATEGORY_CONTROL,...)不一致；影响：依赖IsHasCategory(CATEGORY_CONTROL)的效果判定无法识别本卡包含控制权变更类别；应在e1注册处补上e1:SetCategory(CATEGORY_CONTROL)。
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and Duel.GetControl(tc,1-tp)~=0 then
		tc:RegisterFlagEffect(91148083,RESET_EVENT+RESETS_STANDARD,0,0)
		-- 下次的对方的结束阶段时，选择的怪兽破坏，对方场上存在的卡全部从游戏中除外。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetCondition(c91148083.rmcon)
		e1:SetOperation(c91148083.rmop)
		e1:SetLabelObject(tc)
		e1:SetReset(RESET_PHASE+PHASE_END+RESET_OPPO_TURN,1)
		-- 将下次对方结束阶段破坏目标怪兽并除外对方全场卡的持续效果注册给玩家tp。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 定义延迟效果的Condition函数：仅在当前回合玩家为对方(Duel.GetTurnPlayer()~=tp)时满足触发条件。
function c91148083.rmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否不是发动玩家tp（即是否为对方回合）。
	return Duel.GetTurnPlayer()~=tp
end
-- 定义延迟效果的Operation函数：检查被转移怪兽是否仍带有标记91148083，若是则以效果破坏该怪兽，并将对方场上所有可除外的卡表侧表示除外。
function c91148083.rmop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffect(91148083)==0 then return end
	-- 以效果原因破坏被标记的目标怪兽tc。
	Duel.Destroy(tc,REASON_EFFECT)
	-- 获取对方场上所有可被除外的卡片组。
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果原因将对方场上所有可除外的卡片g以表侧表示从游戏中除外。
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
