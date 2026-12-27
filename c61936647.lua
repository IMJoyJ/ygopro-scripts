--幻影剣
-- 效果：
-- 以场上1只表侧表示怪兽为对象才能把这张卡发动。「幻影剑」的②的效果1回合只能使用1次。
-- ①：作为对象的怪兽的攻击力上升800，被战斗·效果破坏的场合，可以作为代替把这张卡破坏。那只怪兽从场上离开时这张卡破坏。
-- ②：把墓地的这张卡除外，以自己墓地1只「幻影骑士团」怪兽为对象才能发动。那只怪兽特殊召唤。这个效果特殊召唤的怪兽从场上离开的场合除外。
function c61936647.initial_effect(c)
	-- 以场上1只表侧表示怪兽为对象才能把这张卡发动。（脚本缺陷：target第57行误写了CATEGORY_DISABLE操作信息，幻影剑并无无效效果）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 限制发动条件为伤害步骤以外或伤害计算前（aux.dscon）
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c61936647.target)
	e1:SetOperation(c61936647.tgop)
	c:RegisterEffect(e1)
	-- ①：作为对象的怪兽的攻击力上升800
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_TARGET)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_SZONE)
	e3:SetValue(800)
	c:RegisterEffect(e3)
	-- 被战斗·效果破坏的场合，可以作为代替把这张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EFFECT_DESTROY_REPLACE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e4:SetTarget(c61936647.reptg)
	e4:SetValue(c61936647.repval)
	e4:SetOperation(c61936647.repop)
	c:RegisterEffect(e4)
	-- 那只怪兽从场上离开时这张卡破坏。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCode(EVENT_LEAVE_FIELD)
	e5:SetCondition(c61936647.descon)
	e5:SetOperation(c61936647.desop)
	c:RegisterEffect(e5)
	-- ②：把墓地的这张卡除外，以自己墓地1只「幻影骑士团」怪兽为对象才能发动。那只怪兽特殊召唤。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(61936647,1))
	e6:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e6:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e6:SetType(EFFECT_TYPE_QUICK_O)
	e6:SetCode(EVENT_FREE_CHAIN)
	e6:SetRange(LOCATION_GRAVE)
	e6:SetCountLimit(1,61936647)
	-- 发动②效果的cost：将墓地的这张卡除外（aux.bfgcost）
	e6:SetCost(aux.bfgcost)
	e6:SetTarget(c61936647.sptg)
	e6:SetOperation(c61936647.spop)
	c:RegisterEffect(e6)
end
-- 卡牌发动时的取对象处理：选择场上1只表侧表示怪兽作为持续对象（脚本缺陷：第57行误留CATEGORY_DISABLE）
function c61936647.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 检查场上是否存在可作为对象的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择要作为对象的表侧表示怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 选择场上1只表侧表示怪兽作为对象
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 声明CATEGORY_DISABLE操作信息（真实缺陷YGO316：复制粘贴残留错误！幻影剑效果不含任何无效效果，e1的SetCategory也仅设为CATEGORY_ATKCHANGE，此处误声明CATEGORY_DISABLE可能导致误触发或影响AI/插件判定，应删除该行）
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- 卡牌发动时的效果处理：若此卡和对象怪兽均仍相关联且对象为表侧表示，建立持续对象关联
function c61936647.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		c:SetCardTarget(tc)
	end
end
-- 代破对象过滤：是此卡持续对象、因战斗或效果被破坏且非代破原因
function c61936647.repfilter(c,e)
	return e:GetHandler():IsHasCardTarget(c) and c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- 代破确认：检查此卡自身可被破坏且未处于破坏确定状态，且有持续对象将要被破坏，随后询问玩家是否代破
function c61936647.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDestructable(e) and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
		and eg:IsExists(c61936647.repfilter,1,nil,e) end
	-- 询问玩家是否发动这张卡的代替破坏效果
	return Duel.SelectEffectYesNo(tp,c,96)
end
-- 指定本效果实际代替破坏的卡片范围
function c61936647.repval(e,c)
	return c61936647.repfilter(c,e)
end
-- 代破执行：将这张卡作为代替破坏
function c61936647.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果兼代替破坏的原因破坏这张卡
	Duel.Destroy(e:GetHandler(),REASON_EFFECT+REASON_REPLACE)
end
-- 自毁条件：此卡未处于破坏确定状态，且持续对象怪兽在离场卡片组中
function c61936647.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsStatus(STATUS_DESTROY_CONFIRMED) then return false end
	local tc=c:GetFirstCardTarget()
	return tc and eg:IsContains(tc)
end
-- 自毁执行：对象怪兽离场时破坏这张卡
function c61936647.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果破坏这张卡
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
-- ②效果的苏生对象过滤：可特殊召唤的「幻影骑士团」怪兽
function c61936647.spfilter(c,e,tp)
	return c:IsSetCard(0x10db) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的取对象及发动前处理：检查怪兽区有空位且墓地存在可作为对象的「幻影骑士团」怪兽
function c61936647.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c61936647.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区域是否有可用的空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在可作为对象的「幻影骑士团」怪兽
		and Duel.IsExistingTarget(c61936647.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示玩家选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 选择自己墓地1只「幻影骑士团」怪兽作为对象
	local g=Duel.SelectTarget(tp,c61936647.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 声明本次效果将特殊召唤选中的对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的处理：特殊召唤对象怪兽，并赋予其离场时除外的重定向效果
function c61936647.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区域已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 若对象怪兽仍与效果相关联则以表侧表示将其特殊召唤
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 这个效果特殊召唤的怪兽从场上离开的场合除外。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		tc:RegisterEffect(e1,true)
	end
end
