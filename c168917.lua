--ヴァイロン・ハプト
-- 效果：
-- 1回合1次，可以选择当作装备卡使用在自己场上存在的1张名字带有「大日」的怪兽卡表侧守备表示特殊召唤。这个效果特殊召唤的怪兽从场上离开的场合从游戏中除外。
function c168917.initial_effect(c)
	-- 1回合1次，可以选择当作装备卡使用在自己场上存在的1张名字带有「大日」的怪兽卡表侧守备表示特殊召唤。这个效果特殊召唤的怪兽从场上离开的场合从游戏中除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(168917,0))  --"特殊召唤"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c168917.sptg)
	e1:SetOperation(c168917.spop)
	c:RegisterEffect(e1)
end
-- 过滤自己魔陷区可作为特殊召唤对象的卡：表侧表示、当前有装备对象（当作装备卡使用）、卡名含「大日」且可表侧守备表示特殊召唤
function c168917.filter(c,e,tp)
	return c:IsFaceup() and c:GetEquipTarget() and c:IsSetCard(0x30) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 发动时校验与取对象检查：校验对象转移合法性，确认自己有可用怪兽区且魔陷区存在满足 filter 的可取对象卡
function c168917.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and c168917.filter(chkc,e,tp) end
	-- 检查自己场上至少有1个可用的怪兽区
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己魔陷区是否存在至少1张满足 filter 且可成为本效果对象的卡
		and Duel.IsExistingTarget(c168917.filter,tp,LOCATION_SZONE,0,1,nil,e,tp) end
	-- 向自己发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己选择自己魔陷区1张满足 filter 的卡作为本次效果的对象
	local g=Duel.SelectTarget(tp,c168917.filter,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	-- 设置当前连锁的特殊召唤操作信息（对象为选中的卡，数量为1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果处理：若对象卡仍与本效果关联且将其表侧守备表示特殊召唤成功，则对其施加离场除外重定向效果
function c168917.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象卡
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡是否仍与本效果关联，并尝试以表侧守备表示特殊召唤到自己场上且确认成功
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)~=0 then
		-- 这个效果特殊召唤的怪兽从场上离开的场合从游戏中除外。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		-- 为特殊召唤的怪兽设置离场重定向效果（离场时改为除外）。【诊断核实/误报】：静态规则 YGO340 提示缺少 EFFECT_FLAG_CANNOT_DISABLE，但据 ocgcore/effect.cpp:74-77，单卡效果仅在 powner==phandler 或置位 EFFECT_FLAG_OWNER_RELATE 时才受 STATUS_DISABLED 影响；此处 e1 的 owner 是哈普托大日而 handler 是被特召的「大日」怪兽 tc（powner~=phandler 且未设 EFFECT_FLAG_OWNER_RELATE），因此 tc 离场前被效果无效不会禁用该重定向。
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		tc:RegisterEffect(e1,true)
	end
end
