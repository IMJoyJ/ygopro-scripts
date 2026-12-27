--エヴォルダー・ウルカノドン
-- 效果：
-- 这张卡用名字带有「进化虫」的怪兽的效果特殊召唤成功时，可以选择自己墓地存在的1只名字带有「进化龙」的怪兽特殊召唤。这个效果特殊召唤的怪兽不能攻击宣言。
function c54266211.initial_effect(c)
	-- 这张卡用名字带有「进化虫」的怪兽的效果特殊召唤成功时，可以选择自己墓地存在的1只名字带有「进化龙」的怪兽特殊召唤。这个效果特殊召唤的怪兽不能攻击宣言。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(54266211,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	-- 设置发动条件为 aux.evospcon，即这张卡是用「进化虫」怪兽的效果特殊召唤的。
	e1:SetCondition(aux.evospcon)
	e1:SetTarget(c54266211.sptg)
	e1:SetOperation(c54266211.spop)
	c:RegisterEffect(e1)
end
-- 定义墓地苏生目标过滤函数：筛选卡名包含「进化龙」（0x604e）且可以被本效果特殊召唤的怪兽。
function c54266211.filter(c,e,tp)
	return c:IsSetCard(0x604e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- e1的目标函数：检查己方怪兽区有空位且墓地有可特召的「进化龙」怪兽，并选择1只作为对象。[规范缺漏 / YGO304] 本效果带 EFFECT_FLAG_CARD_TARGET 且声明了 chkc 参数，但缺少 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c54266211.filter(chkc,e,tp) end 校验。虽对象仅限自己墓地、常见限场上转移对象的效果不会触发，但仍属未按规范处理的 chkc 缺漏，建议补全。
function c54266211.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 发动校验：检查自己场上怪兽区是否有至少1个可用格子。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动校验：检查自己墓地是否存在至少1只满足条件且可成为对象的「进化龙」怪兽。
		and Duel.IsExistingTarget(c54266211.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向己方玩家发送选择要特殊召唤怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从自己墓地选择1只「进化龙」怪兽作为连锁对象。
	local g=Duel.SelectTarget(tp,c54266211.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置特殊召唤操作信息：目标为选中的对象怪兽g，数量1。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- e1的效果处理函数：确认对象仍与效果关联后，将其表侧表示特殊召唤到自己场上，并附加不能攻击宣言的效果。
function c54266211.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选中的墓地对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		-- 这个效果特殊召唤的怪兽不能攻击宣言。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
