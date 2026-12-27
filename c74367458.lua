--ガーディアン・エルマ
-- 效果：
-- 当自己场上存在「蝶之短剑-回音」时才能召唤·反转召唤·特殊召唤。这张卡召唤·特殊召唤成功时，可以从自己的墓地里选择1张装备魔法卡装备在这张卡身上。
function c74367458.initial_effect(c)
	-- 当自己场上存在「蝶之短剑-回音」时才能召唤·反转召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetCondition(c74367458.sumcon)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_FLIP_SUMMON)
	c:RegisterEffect(e2)
	-- 当自己场上存在「蝶之短剑-回音」时才能特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EFFECT_SPSUMMON_CONDITION)
	e3:SetValue(c74367458.sumlimit)
	c:RegisterEffect(e3)
	-- 这张卡召唤·特殊召唤成功时，可以从自己的墓地里选择1张装备魔法卡装备在这张卡身上。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(74367458,0))  --"装备"
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCode(EVENT_SUMMON_SUCCESS)
	e4:SetTarget(c74367458.eqtg)
	e4:SetOperation(c74367458.eqop)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e5)
end
-- 定义存在检查过滤函数：判断是否为表侧表示的「蝶之短剑-回音」（69243953）。
function c74367458.cfilter(c)
	return c:IsFaceup() and c:IsCode(69243953)
end
-- 定义不能召唤/反转召唤的条件函数：若自己场上不存在表侧的「蝶之短剑-回音」则返回true（即禁止召唤·反转召唤）。
function c74367458.sumcon(e)
	-- 检查自己场上（LOCATION_ONFIELD）是否不存在表侧的「蝶之短剑-回音」。
	return not Duel.IsExistingMatchingCard(c74367458.cfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
-- 定义特殊召唤限制函数：仅当特殊召唤执行者sp的场上存在表侧「蝶之短剑-回音」时允许特殊召唤。
function c74367458.sumlimit(e,se,sp,st,pos,tp)
	-- 检查玩家sp场上是否存在表侧的「蝶之短剑-回音」。
	return Duel.IsExistingMatchingCard(c74367458.cfilter,sp,LOCATION_ONFIELD,0,1,nil)
end
-- 定义装备魔法过滤函数：需为装备魔法（TYPE_EQUIP）且能正确装备给目标ec（注：漏检not c:IsForbidden()，见第56行缺陷说明）。
function c74367458.filter(c,ec)
	return c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec)
end
-- 定义装备效果的target函数：校验转对象合法性，确认自己魔陷区有空位且墓地存在可装备给本卡的装备魔法。
function c74367458.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c74367458.filter(chkc,e:GetHandler()) end
	-- 检查自己魔法·陷阱区（LOCATION_SZONE）是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地是否存在至少1张满足filter（可装备给本卡）的装备魔法对象。
		and Duel.IsExistingTarget(c74367458.filter,tp,LOCATION_GRAVE,0,1,nil,e:GetHandler()) end
	-- 向自己发送选择提示：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己墓地选择1张满足filter的装备魔法卡作为对象。
	local g=Duel.SelectTarget(tp,c74367458.filter,tp,LOCATION_GRAVE,0,1,1,nil,e:GetHandler())
	-- 设置操作信息：预计操作离开墓地的卡g（1张）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- 定义装备效果的处理函数：若对象卡仍与效果相关，则将其装备到本卡上。
function c74367458.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的第1个装备魔法对象tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- [真实脚本缺陷/YGO382] 将场外（墓地）装备魔法tc经Duel.Equip置入场上装备给c，但c74367458.filter（第42行）与本行均缺少not c:IsForbidden()校验。经核查ocgcore/operations.cpp第1364行field::equip与CheckEquipTarget均不检查STATUS_FORBIDDEN，违背禁止令相关裁定（fid=14185/14310），会导致受禁止令宣言的装备魔法仍被非法装备置入场上。应在filter中补充and not c:IsForbidden()。
		Duel.Equip(tp,tc,c)
	end
end
