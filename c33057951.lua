--浮上
-- 效果：
-- ①：以自己墓地1只3星以下的鱼族·海龙族·水族怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
-- 【静态分析核查：误报（十六进制字面量风格）】卡文要求鱼族·海龙族·水族，本脚本第15行使用 `c:IsRace(0x60040)` 合并掩码而非具名常量，实际 `RACE_AQUA(0x40)+RACE_FISH(0x20000)+RACE_SEASERPENT(0x40000)=0x60040`，数值完全等价，无规则缺陷；但可读性不如具名常量组合。
function c33057951.initial_effect(c)
	-- ①：以自己墓地1只3星以下的鱼族·海龙族·水族怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c33057951.target)
	e1:SetOperation(c33057951.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选等级3以下、种族属于鱼族·海龙族·水族（0x60040=RACE_AQUA|RACE_FISH|RACE_SEASERPENT）且能被此效果守备表示特殊召唤的怪兽。
function c33057951.filter(c,e,tp)
	return c:IsLevelBelow(3) and c:IsRace(0x60040) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 发动检测与取对象函数：处理目标有效性复检（chkc）以及发动条件检查与选择墓地1只符合条件的怪兽作为对象。
function c33057951.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c33057951.filter(chkc,e,tp) end
	-- 发动条件检查：确认自己主要怪兽区至少有1个空位（LOCATION_MZONE>0）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检查：确认自己墓地存在至少1只满足filter且可成为效果对象的怪兽。
		and Duel.IsExistingTarget(c33057951.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动方提示选择要特殊召唤的卡片。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动方从自己墓地选择1只符合条件的怪兽，并将其设置为本次连锁的对象。
	local g=Duel.SelectTarget(tp,c33057951.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：预计将选中的1只对象怪兽特殊召唤（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果处理函数：获取目标怪兽，若仍在墓地且与本效果保持联系，则将其守备表示特殊召唤到自己场上。
function c33057951.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁发动时指定的第1个目标怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽以表侧守备表示（POS_FACEUP_DEFENSE）特殊召唤到自己场上（不无视召唤条件与苏生限制）。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
