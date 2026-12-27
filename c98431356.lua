--幻影翼
-- 效果：
-- 「幻影翼」的②的效果1回合只能使用1次。
-- ①：以场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力上升500，这个回合只有1次不会被战斗·效果破坏。
-- ②：把墓地的这张卡除外，以自己墓地1只「幻影骑士团」怪兽为对象才能发动。那只怪兽特殊召唤。这个效果特殊召唤的怪兽从场上离开的场合除外。
function c98431356.initial_effect(c)
	-- ①：以场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力上升500，这个回合只有1次不会被战斗·效果破坏。（缺陷提示：target中第35行误写CATEGORY_DISABLE操作信息，详见第35行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 设置发动条件aux.dscon：允许在伤害步骤内且伤害计算前发动。
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c98431356.target)
	e1:SetOperation(c98431356.activate)
	c:RegisterEffect(e1)
	-- ②：这个卡名的②的效果1回合只能使用1次。把墓地的这张卡除外，以自己墓地1只「幻影骑士团」怪兽为对象才能发动。那只怪兽特殊召唤。这个效果特殊召唤的怪兽从场上离开的场合除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(98431356,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,98431356)
	-- 设置发动代价：将墓地的这张卡自身除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c98431356.sptg)
	e2:SetOperation(c98431356.spop)
	c:RegisterEffect(e2)
end
-- ①效果的目标选择与发动检测函数：验证双方场上存在表侧表示怪兽，让玩家选择1只作为对象（缺陷：末尾误调用CATEGORY_DISABLE）。
function c98431356.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动检测：确认双方怪兽区域存在至少1只表侧表示的怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从双方怪兽区域选择1只表侧表示怪兽作为对象并记录到变量g。
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 【缺陷警告 / YGO316 确认属真实缺陷】误登记了CATEGORY_DISABLE（效果无效化）的操作信息；但「幻影翼」①效果仅提高攻击力500并赋予1次战破·效破抗性，完全没有效果无效化，且e1:SetCategory仅设置CATEGORY_ATKCHANGE，此处应为脚本复制粘贴残留错误，会误导AI及检测GetOperationInfo(ev,CATEGORY_DISABLE)的卡片效果，应删去此行。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ①效果的结算处理函数：对象怪兽仍在场上且表侧表示时，使其攻击力永久上升500，并赋予本回合仅1次不会被战斗·效果破坏的抗性。
function c98431356.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽记为tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 那只怪兽的攻击力上升500（注册EFFECT_UPDATE_ATTACK，数值500，离场或变更里侧时重置）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(500)
		tc:RegisterEffect(e1)
		-- 这个回合只有1次不会被战斗·效果破坏（注册EFFECT_INDESTRUCTABLE_COUNT，次数上限1，判定函数valcon，到结束阶段或重置事件解除）。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetCountLimit(1)
		e2:SetValue(c98431356.valcon)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
-- 破坏抗性判定函数：仅对战斗破坏（REASON_BATTLE）或效果破坏（REASON_EFFECT）生效。
function c98431356.valcon(e,re,r,rp)
	return bit.band(r,REASON_BATTLE+REASON_EFFECT)~=0
end
-- 过滤条件：筛选卡名带有「幻影骑士团」（0x10db）且可以被通常条件特殊召唤的怪兽。
function c98431356.spfilter(c,e,tp)
	return c:IsSetCard(0x10db) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标选择与发动检测函数：检查自己怪兽区有空位且墓地有符合spfilter的怪兽，选择1只作为对象并登记特殊召唤信息。
function c98431356.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c98431356.spfilter(chkc,e,tp) end
	-- 发动检测：确认自己怪兽区域至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检测：确认自己墓地存在至少1只符合spfilter的可特殊召唤「幻影骑士团」怪兽。
		and Duel.IsExistingTarget(c98431356.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 提示玩家选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只「幻影骑士团」怪兽作为对象并记录到变量g。
	local g=Duel.SelectTarget(tp,c98431356.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记操作信息：预计特殊召唤对象怪兽g，数量为1。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的结算处理函数：确认怪兽区仍有空位后将对象怪兽特殊召唤，成功时为其添加离场除外重定向效果。
function c98431356.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时再次确认自己怪兽区域仍有空位，否则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取当前连锁的对象怪兽记为tc。
	local tc=Duel.GetFirstTarget()
	-- 检查对象怪兽仍与本效果相关联，以表侧表示特殊召唤到自己场上并确认特殊召唤成功。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 这个效果特殊召唤的怪兽从场上离开的场合除外（赋予EFFECT_LEAVE_FIELD_REDIRECT，目标区域LOCATION_REMOVED，使用RESETS_REDIRECT重置）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		tc:RegisterEffect(e1,true)
	end
end
