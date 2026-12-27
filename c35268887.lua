--ダメージ・トランスレーション
-- 效果：
-- 这个回合自己受到的效果伤害变成一半数值。这个回合的结束阶段时，和受到的效果伤害次数相同数量在自己场上把「幽灵衍生物」（恶魔族·暗·1星·攻/守0）守备表示特殊召唤。
function c35268887.initial_effect(c)
	-- 这个回合自己受到的效果伤害变成一半数值。这个回合的结束阶段时，和受到的效果伤害次数相同数量在自己场上把「幽灵衍生物」（恶魔族·暗·1星·攻/守0）守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetOperation(c35268887.activate)
	c:RegisterEffect(e1)
	if not c35268887.global_check then
		c35268887.global_check=true
		c35268887[0]=0
		c35268887[1]=0
		-- 全局监听效果ge1：记录每回合双方玩家各自受到效果伤害的次数。
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_DAMAGE)
		ge1:SetOperation(c35268887.checkop)
		-- 将全局伤害计数监听效果ge1注册给决斗场地。
		Duel.RegisterEffect(ge1,0)
		-- 全局监听效果ge2：在每个抽卡阶段开始时将双方的效果伤害次数计数器清零。
		local ge2=Effect.CreateEffect(c)
		ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge2:SetCode(EVENT_PHASE_START+PHASE_DRAW)
		ge2:SetOperation(c35268887.clear)
		-- 将全局清零效果ge2注册给决斗场地。
		Duel.RegisterEffect(ge2,0)
	end
end
-- 伤害计数处理函数：当受到的伤害原因包含REASON_EFFECT时，给受伤玩家ep的计数器加1。
function c35268887.checkop(e,tp,eg,ep,ev,re,r,rp)
	if bit.band(r,REASON_EFFECT)~=0 then
		c35268887[ep]=c35268887[ep]+1
	end
end
-- 清零处理函数：将双方玩家的效果伤害次数计数器重置为0。
function c35268887.clear(e,tp,eg,ep,ev,re,r,rp)
	c35268887[0]=0
	c35268887[1]=0
end
-- 这张卡发动时的处理（Operation）函数，为发动玩家注册减伤持续效果e1和结束阶段必发诱发效果e2。
function c35268887.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合自己受到的效果伤害变成一半数值。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(c35268887.val)
	e1:SetReset(RESET_PHASE+PHASE_END,1)
	-- 将效果伤害减半的全局玩家效果e1注册给发动玩家，持续到回合结束。
	Duel.RegisterEffect(e1,tp)
	-- 这个回合的结束阶段时，和受到的效果伤害次数相同数量在自己场上把「幽灵衍生物」（恶魔族·暗·1星·攻/守0）守备表示特殊召唤。（注意脚本缺陷[YGO316]：e2在tokentg中无条件设置了CATEGORY_TOKEN与CATEGORY_SPECIAL_SUMMON的OperationInfo，但完全省略了e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)）
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetDescription(aux.Stringid(35268887,0))  --"特殊召唤Token"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetCountLimit(1)
	e2:SetTarget(c35268887.tokentg)
	e2:SetOperation(c35268887.tokenop)
	e2:SetReset(RESET_PHASE+PHASE_END,1)
	-- 将结束阶段必发诱发效果e2注册给发动玩家，持续到回合结束。
	Duel.RegisterEffect(e2,tp)
end
-- 减伤数值计算函数：若伤害原因包含REASON_EFFECT，则将伤害值减半并向下取整；否则保持不变。
function c35268887.val(e,re,dam,r,rp,rc)
	if bit.band(r,REASON_EFFECT)~=0 then
		return math.floor(dam/2)
	else return dam end
end
-- e2的发动检查与操作信息设置（Target）函数：检测本回合受伤次数ct>0、是否受青眼精灵龙（同时特召限制）影响、空位及衍生物特召许可。
function c35268887.tokentg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=c35268887[tp]
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return ct>0 and (ct==1 or not Duel.IsPlayerAffectedByEffect(tp,59822133))
		-- 检查自己怪兽区域是否有至少ct个可用空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>=ct
		-- 检查玩家当前是否允许守备表示特殊召唤「幽灵衍生物」（恶魔族·暗·1星·攻/守0）。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,35268888,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_FIEND,ATTRIBUTE_DARK,POS_FACEUP_DEFENSE) end
	-- 设置连锁操作信息：预期生成ct只衍生物（CATEGORY_TOKEN）。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,ct,0,0)
	-- 设置连锁操作信息：预期特殊召唤ct只衍生物（CATEGORY_SPECIAL_SUMMON）。（真实缺陷[YGO316]：此处顶层无条件声明了CATEGORY_SPECIAL_SUMMON与CATEGORY_TOKEN的OperationInfo，但效果e2完全省略了SetCategory，直接检查effect->category的效果/AI无法识别e2包含特殊召唤与衍生物分类，应在e2创建时补充e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,ct,0,0)
end
-- e2的效果处理（Operation）函数：再次校验青眼精灵龙限制、场地空位及衍生物特召许可，不满足则直接返回。
function c35268887.tokenop(e,tp,eg,ep,ev,re,r,rp)
	local ct=c35268887[tp]
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if (ct>1 and Duel.IsPlayerAffectedByEffect(tp,59822133))
		-- 检查当前自己怪兽区域的可用空位是否少于本回合受到效果伤害的次数ct。
		or Duel.GetLocationCount(tp,LOCATION_MZONE)<ct
		-- 检查当前是否无法守备表示特殊召唤「幽灵衍生物」。
		or not Duel.IsPlayerCanSpecialSummonMonster(tp,35268888,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_FIEND,ATTRIBUTE_DARK,POS_FACEUP_DEFENSE) then return end
	for i=1,ct do
		-- 创建1只「幽灵衍生物」（35268888）。
		local token=Duel.CreateToken(tp,35268888)
		-- 将创建的「幽灵衍生物」以表侧守备表示执行分步特殊召唤。
		Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
	-- 完成全部「幽灵衍生物」的同时特殊召唤结算并统一触发相关时点。
	Duel.SpecialSummonComplete()
end
