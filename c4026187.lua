--妖精伝姫を語る者
-- 效果：
-- 光属性「妖精传姬」怪兽＋魔法师族怪兽
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：这张卡用「妖精王子」为素材作融合召唤的场合才能发动。对方场上的卡全部破坏，给与对方破坏数量×500伤害。
-- ②：自己的「妖精传姬」怪兽不会被战斗破坏。
-- ③：对方把魔法·陷阱·怪兽的效果发动时，从自己的手卡·墓地把1张「妖精传姬」卡除外才能发动。那个发动无效并破坏。
local s,id,o=GetID()
-- 注册卡片的融合召唤手续与①②③效果。注意：e1 的 SetCategory 漏写了 CATEGORY_DAMAGE（见 YGO402）。
function s.initial_effect(c)
	-- 记录本卡效果文本中记载的卡名「妖精王子」（19144623）。
	aux.AddCodeList(c,19144623)
	c:EnableReviveLimit()
	-- 注册融合召唤手续：光属性「妖精传姬」怪兽＋魔法师族怪兽，允许使用融合代替素材。
	aux.AddFusionProcFun2(c,s.mfilter,aux.FilterBoolFunction(Card.IsRace,RACE_SPELLCASTER),true)
	-- ①：这张卡用「妖精王子」为素材作融合召唤的场合才能发动。对方场上的卡全部破坏，给与对方破坏数量×500伤害。（注意：e1:SetCategory(CATEGORY_DESTROY) 漏写了 CATEGORY_DAMAGE，存在真实缺陷 YGO402，会导致依赖 e:GetCategory() 的分类判断遗漏效果伤害属性；应改为 e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"破坏效果"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.descon)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	-- 辅助实现①效果的素材检查：在融合召唤时记录本次融合素材是否包含「妖精王子」。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_MATERIAL_CHECK)
	e2:SetValue(s.valcheck)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
	-- ②：自己的「妖精传姬」怪兽不会被战斗破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	-- 将②效果的战斗破坏抗性适用对象限定为自己场上表侧表示的「妖精传姬」怪兽。
	e3:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x1db))
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- ③：对方把魔法·陷阱·怪兽的效果发动时，从自己的手卡·墓地把1张「妖精传姬」卡除外才能发动。那个发动无效并破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"发动无效"
	e4:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.negcon)
	e4:SetCost(s.negcost)
	e4:SetTarget(s.negtg)
	e4:SetOperation(s.negop)
	c:RegisterEffect(e4)
end
-- 定义第一融合素材的筛选条件：字段为「妖精传姬」且属性为光属性。
function s.mfilter(c,e,sp)
	return c:IsFusionSetCard(0x1db) and c:IsFusionAttribute(ATTRIBUTE_LIGHT)
end
-- 判定①效果的发动条件：本次融合素材标记为1（包含「妖精王子」）且自身是以融合召唤方式特殊召唤。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetLabel()==1 and e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- ①效果的发动检查与操作信息设置：确认对方场上有卡，并登记破坏与伤害的 OperationInfo。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方场上所有卡片（作为预计破坏的目标组）。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	if chk==0 then return g:GetCount()>0 end
	-- 登记破坏效果的操作信息，目标为对方场上的全部卡，数量为当前场上的卡数。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	-- 登记效果伤害的操作信息，目标玩家为对方，预计伤害值为对方场上卡数×500。（注意：此处已登记 CATEGORY_DAMAGE，但 e1:SetCategory 漏写了该分类）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,g:GetCount()*500)
end
-- ①效果的处理：破坏对方场上的全部卡，并给与对方实际破坏数量×500的效果伤害。（缺陷提示：YGO402，e1 的 SetCategory 缺失 CATEGORY_DAMAGE）
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时重新获取对方场上所有卡片。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	if g:GetCount()>0 then
		-- 以效果破坏对方场上的全部卡，并记录实际成功破坏的数量 ct。
		local ct=Duel.Destroy(g,REASON_EFFECT)
		if ct~=0 then
			-- 【真实缺陷 / YGO402】效果结算时调用 Duel.Damage 对对方造成 ct×500 伤害，但 e1:SetCategory(CATEGORY_DESTROY) 未包含 CATEGORY_DAMAGE。虽然 destg 已调用 SetOperationInfo 登记伤害，但基于 e:GetCategory() 的引擎/静态/AI 分类检查会漏判该效果含伤害。正确做法是将 e1 的 SetCategory 改为 CATEGORY_DESTROY+CATEGORY_DAMAGE。
			Duel.Damage(1-tp,ct*500,REASON_EFFECT)
		end
	end
end
-- 素材检查回调：检查融合素材中是否包含卡号为 19144623（「妖精王子」）的卡，并将结果（1或0）写入 e1 的 label。
function s.valcheck(e,c)
	local g=c:GetMaterial()
	if g:IsExists(Card.IsFusionCode,1,nil,19144623) then
		e:GetLabelObject():SetLabel(1)
	else
		e:GetLabelObject():SetLabel(0)
	end
end
-- ③效果的发动条件：由对方发动连锁、自身未被战斗破坏确定，且该连锁发动可以被无效。
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动方为对方、自身未处于战斗破坏状态，且当前连锁 ev 的发动可被无效。
	return rp==1-tp and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev)
end
-- 定义③效果的代价筛选条件：属于「妖精传姬」字段且可以作为代价除外。
function s.cfilter(c)
	return c:IsSetCard(0x1db) and c:IsAbleToRemoveAsCost()
end
-- ③效果的代价支付：从自己的手卡或墓地选择1张「妖精传姬」卡表侧表示除外。
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查手卡和墓地中是否存在至少1张可作为代价除外的「妖精传姬」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家发送选择要除外的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己手卡和墓地中选取1张满足条件的「妖精传姬」卡。
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的「妖精传姬」卡以表侧表示、代价原因除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ③效果的目标检查与操作信息设置：登记无效发动，若来源卡可被破坏且与该效果有关联则同时登记破坏。
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记使对方连锁发动无效的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 在发动源卡片可破坏且仍与该效果有关联时，登记将其破坏的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ③效果的处理：将对方的效果发动无效；若成功无效且发动源卡片仍与该连锁有关联，则将其破坏。
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试无效连锁 ev 的发动，并确认发动源卡片是否仍与该连锁有关联。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToChain(ev) then
		-- 以效果破坏对方发动该效果的卡片。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
