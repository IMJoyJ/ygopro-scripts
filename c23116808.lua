--怨念の魂 業火
-- 效果：
-- ①：自己场上有炎属性怪兽存在的场合，这张卡可以从手卡特殊召唤。
-- ②：这张卡的①的方法特殊召唤成功的场合，以自己场上1只炎属性怪兽为对象发动。那只自己的炎属性怪兽破坏。
-- ③：把这张卡以外的自己场上1只炎属性怪兽解放才能发动。这张卡的攻击力直到回合结束时上升500。
-- ④：自己准备阶段发动。在自己场上把1只「火之玉衍生物」（炎族·炎·1星·攻/守100）守备表示特殊召唤。
function c23116808.initial_effect(c)
	-- ①：自己场上有炎属性怪兽存在的场合，这张卡可以从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c23116808.spcon)
	e1:SetValue(SUMMON_VALUE_SELF)
	c:RegisterEffect(e1)
	-- ②：这张卡的①的方法特殊召唤成功的场合，以自己场上1只炎属性怪兽为对象发动。那只自己的炎属性怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(23116808,0))  --"破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(c23116808.descon)
	e2:SetTarget(c23116808.destg)
	e2:SetOperation(c23116808.desop)
	c:RegisterEffect(e2)
	-- ④：自己准备阶段发动。在自己场上把1只「火之玉衍生物」（炎族·炎·1星·攻/守100）守备表示特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(23116808,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c23116808.tkcon)
	e3:SetTarget(c23116808.tktg)
	e3:SetOperation(c23116808.tkop)
	c:RegisterEffect(e3)
	-- ③：把这张卡以外的自己场上1只炎属性怪兽解放才能发动。这张卡的攻击力直到回合结束时上升500。（注：atkop中第98行存在YGO401真缺陷，SetReset缺少RESET_DISABLE）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(23116808,2))  --"攻击上升"
	e4:SetCategory(CATEGORY_ATKCHANGE)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCost(c23116808.atkcost)
	e4:SetOperation(c23116808.atkop)
	c:RegisterEffect(e4)
end
-- 过滤条件函数：筛选表侧表示且属性为炎属性的怪兽。
function c23116808.spfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE)
end
-- ①的特殊召唤手续条件：确认控制者怪兽区有空位，且自己场上存在至少1只表侧表示的炎属性怪兽。
function c23116808.spcon(e,c)
	if c==nil then return true end
	-- 检查控制者自己的怪兽区域是否还有至少1个空位可供特殊召唤。
	return Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
		-- 检查自己怪兽区域是否存在至少1只满足spfilter（表侧炎属性）的怪兽。
		and Duel.IsExistingMatchingCard(c23116808.spfilter,c:GetControler(),LOCATION_MZONE,0,1,nil)
end
-- ②效果发动条件：确认这张卡是通过自身①的特殊召唤方法（SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF）出场的。
function c23116808.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- ②效果的目标过滤函数：筛选表侧表示的炎属性怪兽。
function c23116808.desfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE)
end
-- ②效果的取对象与信息登记：必发效果chk==0返回true，提示玩家选择自己场上1只表侧炎属性怪兽作为破坏对象并登记CATEGORY_DESTROY。
function c23116808.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c23116808.desfilter(chkc) end
	if chk==0 then return true end
	-- 向tp发送选择提示「请选择要破坏的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让tp从自己怪兽区域选择1只表侧炎属性怪兽作为本连锁的对象。
	local g=Duel.SelectTarget(tp,c23116808.desfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记破坏操作信息（CATEGORY_DESTROY），目标为所选的1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ②效果处理：取得发动时指定的对象怪兽，若该卡仍与本效果关联则用效果破坏。
function c23116808.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁发动时选择的第一个对象卡。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将对象怪兽以效果破坏（REASON_EFFECT）送去墓地。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- ④效果发动条件：确认当前为自己的回合。
function c23116808.tkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否等于效果控制者tp。
	return Duel.GetTurnPlayer()==tp
end
-- ④效果的信息登记：必发效果chk==0返回true，登记生成1只衍生物（CATEGORY_TOKEN）及特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）的操作信息。
function c23116808.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记生成1只衍生物的操作信息（CATEGORY_TOKEN）。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记特殊召唤1只怪兽的操作信息（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- ④效果处理：确认自己怪兽区有空位且玩家可守备表示特殊召唤「火之玉衍生物」（23116809），随后创建并守备表示特殊召唤该衍生物。
function c23116808.tkop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区域已无空位（少于1格），则终止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	-- 检查玩家tp是否可以守备表示特殊召唤参数为火之玉衍生物（23116809、炎族·炎·1星·攻守100）的衍生物。
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,23116809,0,TYPES_TOKEN_MONSTER,100,100,1,RACE_PYRO,ATTRIBUTE_FIRE,POS_FACEUP_DEFENSE) then return end
	-- 为玩家tp生成1张卡号为23116809的「火之玉衍生物」卡片实例。
	local token=Duel.CreateToken(tp,23116809)
	-- 将生成的「火之玉衍生物」以表侧守备表示特殊召唤到tp的怪兽区域。
	Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ③效果的发动代价：chk==0时检查是否存在除自身以外的可解放炎属性怪兽；实际支付时选择并解放1只。
function c23116808.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查tp场上是否存在至少1只除这张卡自身（e:GetHandler()）以外的可解放炎属性怪兽。
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsAttribute,1,e:GetHandler(),ATTRIBUTE_FIRE) end
	-- 让tp从自己场上选择1只除这张卡自身以外的炎属性怪兽作为解放代价。
	local g=Duel.SelectReleaseGroup(tp,Card.IsAttribute,1,1,e:GetHandler(),ATTRIBUTE_FIRE)
	-- 将选中的怪兽以代价原因（REASON_COST）解放。
	Duel.Release(g,REASON_COST)
end
-- ③效果处理：若自身表侧表示且仍与效果关联，则给自己施加直到回合结束时攻击力上升500的单体效果（注：第98行SetReset缺少RESET_DISABLE，属YGO401真缺陷）。
function c23116808.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的攻击力直到回合结束时上升500。（注：第98行SetReset缺少RESET_DISABLE，被临时无效结束后会错误回弹）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- 【真缺陷/YGO401】缺少RESET_DISABLE：本效果为仅作用于自身的攻击力变化效果（owner==handler）。按官方OCG FAQ 18191，自身攻守变化效果在受到无限泡影/效果遮蒙者等无效时适用消失且临时无效结束后不会恢复；而在ocgcore（card.cpp:1749-1750、field.cpp:2065-2066）中缺少RESET_DISABLE会导致该效果仅在STATUS_DISABLED期间被暂时压制（effect.cpp:76），临时无效结束后攻击力+500会错误回弹。应在SetReset中补充+RESET_DISABLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(500)
		c:RegisterEffect(e1)
	end
end
