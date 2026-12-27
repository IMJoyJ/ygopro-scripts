--水舞台
-- 效果：
-- ①：自己场上的水属性怪兽不会被和水属性以外的怪兽的战斗破坏。
-- ②：自己场上的「水伶女」怪兽不受对方怪兽的效果影响。
-- ③：这张卡从场上送去墓地的场合，以自己墓地1只水族怪兽为对象才能发动。那只怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是水族怪兽不能特殊召唤。
function c29047353.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己场上的水属性怪兽不会被和水属性以外的怪兽的战斗破坏。通过 EFFECT_TYPE_FIELD + EFFECT_INDESTRUCTABLE_BATTLE 实现战破抗性。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	-- 设置①效果的适用对象过滤条件：仅适用自己场上属性包含水属性（ATTRIBUTE_WATER）的怪兽。
	e2:SetTarget(aux.TargetBoolFunction(Card.IsAttribute,ATTRIBUTE_WATER))
	e2:SetValue(c29047353.indval)
	c:RegisterEffect(e2)
	-- ②：自己场上的「水伶女」怪兽不受对方怪兽的效果影响。通过 EFFECT_TYPE_FIELD + EFFECT_IMMUNE_EFFECT 实现效果免疫。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(LOCATION_MZONE,0)
	-- 设置②效果的适用对象过滤条件：仅适用自己场上字段带有「水伶女」（0xcd）的怪兽。
	e3:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0xcd))
	e3:SetValue(c29047353.efilter)
	c:RegisterEffect(e3)
	-- ③：这张卡从场上送去墓地的场合，以自己墓地1只水族怪兽为对象才能发动。那只怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是水族怪兽不能特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e4:SetCondition(c29047353.spcon)
	e4:SetTarget(c29047353.sptg)
	e4:SetOperation(c29047353.spop)
	c:RegisterEffect(e4)
end
-- ①效果的值函数 indval：判定与自己水属性怪兽进行战斗的对方怪兽 c 是否属于「水属性以外的怪兽」。
function c29047353.indval(e,c)
	-- 【静态诊断核实 / YGO392】卡文提及「水属性以外」，此处写成 c:GetAttribute()~=ATTRIBUTE_WATER。经核查官方 FAQ fid=23509 与 ocgcore/libcard.cpp:1300-1310，对于同时拥有水属性及其他属性的多属性怪兽（如光/炎/风+水），GetAttribute()~=ATTRIBUTE_WATER 与标准写法 IsNonAttribute(ATTRIBUTE_WATER) 都会返回 true（按官方裁定，该类多属性怪兽既视作水属性也视作水属性以外）。真正存在差异的是无属性（0）等非标准位情况，此时 ~=ATTRIBUTE_WATER 会返回 true 而 IsNonAttribute(ATTRIBUTE_WATER) 返回 false。因此严格来说多属性并不会在此处错判，但建议按引擎标准惯用法改用 c:IsNonAttribute(ATTRIBUTE_WATER)（或 IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_WATER)）。
	return c:GetAttribute()~=ATTRIBUTE_WATER
end
-- ②效果的免疫过滤函数 efilter：当效果 te 的持有玩家不是本卡控制者（即对方效果），且属于怪兽效果（TYPE_MONSTER）时返回 true，使「水伶女」怪兽不受其影响。
function c29047353.efilter(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and te:IsActiveType(TYPE_MONSTER)
end
-- ③效果的发动条件：检查这张卡送去墓地前的位置是否在场上（LOCATION_ONFIELD）。
function c29047353.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 定义③效果的墓地过滤条件：检查怪兽是否为水族（RACE_AQUA）且能被本效果特殊召唤。
function c29047353.spfilter(c,e,tp)
	return c:IsRace(RACE_AQUA) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的目标函数：在 chkc 分支校验对象是否仍为自己墓地的合法水族怪兽，在 chk==0 分支确认发动条件。
function c29047353.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c29047353.spfilter(chkc,e,tp) end
	-- 发动条件校验（chk==0）：确认自己怪兽区至少有1个空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 继续发动条件校验：确认自己墓地至少存在1只满足 spfilter 的水族怪兽可作为对象。
		and Duel.IsExistingTarget(c29047353.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动玩家发送提示信息：提示「请选择要特殊召唤的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家从自己墓地选择1只满足 spfilter 的水族怪兽作为本连锁的对象。
	local g=Duel.SelectTarget(tp,c29047353.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：宣告本连锁将特殊召唤已选的对象怪兽 g。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果的处理函数：若对象怪兽仍与本效果关联则以表侧表示特殊召唤，无论是否成功，均施加直到回合结束时自己不是水族怪兽不能特殊召唤的限制。
function c29047353.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取③效果发动时选择的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽 tc 以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
	-- 这个效果的发动后，直到回合结束时自己不是水族怪兽不能特殊召唤。注册持续到回合结束时的玩家特召限制效果。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c29047353.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将水族特召限制效果注册到发动玩家 tp 身上。
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制过滤函数 splimit：当要特殊召唤的怪兽 c 的种族不等于水族（RACE_AQUA）时返回 true，禁止其特殊召唤。
function c29047353.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return c:GetRace()~=RACE_AQUA
end
