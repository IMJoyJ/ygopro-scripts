--エルシャドール・ウェンディゴ
-- 效果：
-- 「影依」怪兽＋风属性怪兽
-- 这张卡用融合召唤才能从额外卡组特殊召唤。这个卡名的①的效果1回合只能使用1次。
-- ①：以自己场上1只怪兽为对象才能发动。这个回合，那只怪兽不会被和特殊召唤的对方怪兽的战斗破坏。这个效果在对方回合也能发动。
-- ②：这张卡被送去墓地的场合，以自己墓地1张「影依」魔法·陷阱卡为对象才能发动。那张卡加入手卡。
function c74009824.initial_effect(c)
	c:EnableReviveLimit()
	-- 定义「影依」融合怪兽的融合素材要求：「影依」怪兽＋风属性怪兽。
	aux.AddFusionProcShaddoll(c,ATTRIBUTE_WIND)
	-- 这张卡用融合召唤才能从额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetCode(EFFECT_SPSUMMON_CONDITION)
	e2:SetRange(LOCATION_EXTRA)
	e2:SetValue(c74009824.splimit)
	c:RegisterEffect(e2)
	-- 这个卡名的①的效果1回合只能使用1次。①：以自己场上1只怪兽为对象才能发动。这个回合，那只怪兽不会被和特殊召唤的对方怪兽的战斗破坏。这个效果在对方回合也能发动。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(74009824,0))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,74009824)
	e3:SetTarget(c74009824.indtg)
	e3:SetOperation(c74009824.indop)
	-- 【真实缺陷 / YGO400】缺少能否进入战斗阶段的发动条件检查：e3 仅赋予对象怪兽“本回合不会被和特殊召唤的对方怪兽的战斗破坏”的纯战阶临时效果，却未设置 SetCondition(aux.bpcon)。核查 ocgcore/field.cpp:3671 与官方补充说明（cid=11567 未给出 MP2/先攻第1回合可发动的例外），按 OCG 纯战阶效果防空发通用裁定，在无法进入战斗阶段的回合（先攻第1回合、受到跳过战阶 EFFECT_CANNOT_BP 影响）以及主要阶段2、结束阶段不应允许空发。影响：当前脚本可在先攻第1回合、主要阶段2、结束阶段及战阶被跳过回合非法发动。正确做法：补充 e3:SetCondition(aux.bpcon)（同时放行可进战阶前的阶段与战斗阶段内发动）。
	c:RegisterEffect(e3)
	-- ②：这张卡被送去墓地的场合，以自己墓地1张「影依」魔法·陷阱卡为对象才能发动。那张卡加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(74009824,1))
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e4:SetTarget(c74009824.thtg)
	e4:SetOperation(c74009824.thop)
	c:RegisterEffect(e4)
end
-- 定义特殊召唤限制值函数：仅当特殊召唤方式包含融合召唤（SUMMON_TYPE_FUSION）时才允许从额外卡组特殊召唤。
function c74009824.splimit(e,se,sp,st)
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
end
-- 定义①效果的发动校验与取对象函数：校验我方怪兽区存在至少1只怪兽（支持里侧守备表示，依据官方裁定），并选取其中1只作为对象。
function c74009824.indtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) end
	-- 发动前校验：确认我方怪兽区存在至少1只可成为效果对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动方提示“请选择效果的对象”的选择消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动方从我方怪兽区选择1只怪兽并设为当前连锁的对象。
	Duel.SelectTarget(tp,nil,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 定义①效果的处理函数：获取对象怪兽，若仍与本效果保持联系，则为其附加直到回合结束时不会被与特殊召唤的对方怪兽的战斗破坏的效果。
function c74009824.indop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 这个回合，那只怪兽不会被和特殊召唤的对方怪兽的战斗破坏。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(c74009824.indval)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 定义战破耐性的判定值函数：仅当战斗对手怪兽是通过特殊召唤出场的怪兽（SUMMON_TYPE_SPECIAL）时返回true（即不会被其战斗破坏）。
function c74009824.indval(e,c)
	return c:IsSummonType(SUMMON_TYPE_SPECIAL)
end
-- 定义②效果的过滤函数：筛选字段属于「影依」（0x9d）、类型为魔法或陷阱且能够加入手卡的卡片。
function c74009824.thfilter(c)
	return c:IsSetCard(0x9d) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- 定义②效果的发动校验与取对象函数：校验我方墓地是否存在可回收的「影依」魔法·陷阱卡，选取1张为对象并登记加入手卡的操作信息。
function c74009824.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c74009824.thfilter(chkc) end
	-- 发动前校验：确认我方墓地存在至少1张满足thfilter条件且可成为对象的「影依」魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingTarget(c74009824.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向发动方提示“请选择要加入手牌的卡”的选择消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动方从我方墓地选择1张满足thfilter条件的卡片并设为当前连锁的对象。
	local g=Duel.SelectTarget(tp,c74009824.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记当前连锁的预期操作信息为将选定对象卡g（1张）加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 定义②效果的处理函数：获取对象卡，若仍与本效果保持联系则将其加入手卡。
function c74009824.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象卡tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果方式（REASON_EFFECT）将对象卡tc加入其持有者的手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
