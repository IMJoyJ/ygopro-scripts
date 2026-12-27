--EMシール・イール
-- 效果：
-- ←3 【灵摆】 3→
-- ①：1回合1次，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽的效果直到回合结束时无效。
-- 【怪兽效果】
-- ①：这张卡召唤·特殊召唤成功时，以对方场上盖放的1张魔法·陷阱卡为对象才能发动。这个回合，那张卡不能发动。双方不能对应这个效果的发动把魔法·陷阱·怪兽的效果发动。
function c33833230.initial_effect(c)
	-- 调用辅助函数为本灵摆怪兽添加灵摆属性（灵摆召唤、作为灵摆卡在灵摆区发动等基础效果）。
	aux.EnablePendulumAttribute(c)
	-- 【灵摆效果】①：1回合1次，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽的效果直到回合结束时无效。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(33833230,0))
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c33833230.distg)
	e1:SetOperation(c33833230.disop)
	c:RegisterEffect(e1)
	-- 【怪兽效果】①：这张卡召唤·特殊召唤成功时，以对方场上盖放的1张魔法·陷阱卡为对象才能发动。这个回合，那张卡不能发动。双方不能对应这个效果的发动把魔法·陷阱·怪兽的效果发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(33833230,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetTarget(c33833230.lcktg)
	e2:SetOperation(c33833230.lckop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- 灵摆效果（e1）的目标函数，验证并选取对方怪兽区1只表侧表示且未被无效的效果怪兽（aux.NegateMonsterFilter）作为对象，并声明无效操作信息。
function c33833230.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象合法性校验（chkc），确认目标位于对方怪兽区且符合aux.NegateMonsterFilter条件。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and aux.NegateMonsterFilter(chkc) end
	-- 发动前检查（chk==0）：确认对方怪兽区存在至少1只符合aux.NegateMonsterFilter且可作为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向当前玩家发送选择提示，界面显示「请选择要无效的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让玩家选择对方怪兽区1只符合aux.NegateMonsterFilter条件的怪兽作为本效果的取对象目标。
	local g=Duel.SelectTarget(tp,aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息，声明本效果将使刚才选中的1只目标怪兽的效果无效。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- 灵摆效果（e1）的处理函数，若本卡仍与效果有联系（仍在灵摆区）且目标仍表侧在场并与其有联系，则使目标相关连锁无效，并附加直到回合结束时的EFFECT_DISABLE与EFFECT_DISABLE_EFFECT（注意：e2缺少SetValue(RESET_TURN_SET)，属真实脚本缺陷）。
function c33833230.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取发动时选取的目标怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 使与目标怪兽有关的连锁无效，并在其变为里侧表示时重置（RESET_TURN_SET，默认含RESET_CHAIN）。
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那只怪兽的效果直到回合结束时无效。（附加EFFECT_DISABLE，标准重置且在回合结束阶段重置。）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 那只怪兽的效果直到回合结束时无效。（附加EFFECT_DISABLE_EFFECT，但【脚本缺陷/YGO307】缺少e2:SetValue(RESET_TURN_SET)，在ocgcore派生EFFECT_DISABLE_CHAIN时重置标志将不含RESET_TURN_SET，怪兽变为里侧表示时可能无法正确重置无效状态。）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷/YGO307】此处为目标怪兽注册EFFECT_DISABLE_EFFECT时缺少e2:SetValue(RESET_TURN_SET)。依据ocgcore源码（processor.cpp第2067、4115行），卡片受EFFECT_DISABLE_EFFECT影响发动效果时，引擎会创建EFFECT_DISABLE_CHAIN并以RESET_EVENT | deffect->get_value()作为reset_flag；缺少SetValue(RESET_TURN_SET)时get_value()为0，衍生的无效效果不含RESET_TURN_SET，怪兽变为里侧表示时可能无法正确重置无效状态。正确写法应补加e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
-- 怪兽效果（e2/e3）的目标函数，验证并选取对方魔陷区1张里侧盖放的卡作为对象，并设置双方不能对应此效果的发动进行连锁。
function c33833230.lcktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(1-tp) and chkc:IsFacedown() end
	-- 发动前检查（chk==0）：确认对方魔法与陷阱区存在至少1张里侧表示且可作为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFacedown,tp,0,LOCATION_SZONE,1,nil) end
	-- 向当前玩家发送选择提示，界面显示「请选择里侧表示的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEDOWN)  --"请选择里侧表示的卡"
	-- 让玩家选择对方魔法与陷阱区1张里侧表示的卡作为本效果的取对象目标。
	Duel.SelectTarget(tp,Card.IsFacedown,tp,0,LOCATION_SZONE,1,1,nil)
	-- 设定连锁限制为aux.FALSE，使双方玩家都不能对应这个效果的发动把魔法·陷阱·怪兽的效果发动。
	Duel.SetChainLimit(aux.FALSE)
end
-- 怪兽效果（e2/e3）的处理函数，获取目标卡，若其仍为里侧表示且与本效果有联系，则为其施加直到回合结束时不能发动的限制。
function c33833230.lckop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选取的目标盖放卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsFacedown() and tc:IsRelateToEffect(e) then
		-- 这个回合，那张卡不能发动。（对目标里侧卡强制注册EFFECT_CANNOT_TRIGGER，标准重置且在回合结束阶段重置。）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_TRIGGER)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1,true)
	end
end
