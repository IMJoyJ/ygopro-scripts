--スーパービークロイド－モビルベース
-- 效果：
-- 「机人」融合怪兽＋「机人」怪兽
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：以对方场上1只表侧表示怪兽为对象才能发动。把持有那只怪兽的攻击力以下的攻击力的1只「机人」怪兽从卡组·额外卡组特殊召唤。
-- ②：自己·对方的结束阶段以这张卡以外的自己的主要怪兽区域1只「机人」怪兽为对象才能发动。那只自己怪兽回到持有者手卡，这张卡的位置向那个怪兽区域移动。
function c17745969.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合素材为1只「机人」融合怪兽＋1只「机人」怪兽，允许使用融合替代素材。
	aux.AddFusionProcFun2(c,c17745969.matfilter,aux.FilterBoolFunction(Card.IsFusionSetCard,0x16),true)
	-- ①：以对方场上1只表侧表示怪兽为对象才能发动。把持有那只怪兽的攻击力以下的攻击力的1只「机人」怪兽从卡组·额外卡组特殊召唤。（这个卡名的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(17745969,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,17745969)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c17745969.sptg)
	e1:SetOperation(c17745969.spop)
	c:RegisterEffect(e1)
	-- ②：自己·对方的结束阶段以这张卡以外的自己的主要怪兽区域1只「机人」怪兽为对象才能发动。那只自己怪兽回到持有者手卡，这张卡的位置向那个怪兽区域移动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(17745969,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetTarget(c17745969.mvtg)
	e2:SetOperation(c17745969.mvop)
	c:RegisterEffect(e2)
end
-- 融合素材过滤函数：判断该卡作为融合素材时是否同时属于融合怪兽与「机人」(0x16)字段。
function c17745969.matfilter(c)
	return c:IsFusionType(TYPE_FUSION) and c:IsFusionSetCard(0x16)
end
-- ①效果对象筛选函数：判断对方怪兽是否为表侧表示，且自己卡组·额外卡组存在攻击力在其以下、可特殊召唤的「机人」怪兽。
function c17745969.spfilter1(c,e,tp)
	-- 检查目标卡表侧表示，并以该卡当前攻击力为上限检查卡组·额外卡组中是否存在满足 spfilter2 的可特召怪兽。
	return c:IsFaceup() and Duel.IsExistingMatchingCard(c17745969.spfilter2,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,e,tp,c:GetAttack())
end
-- ①效果特召怪兽筛选函数：筛选「机人」怪兽、攻击力在指定值 atk 以下、可被特殊召唤，且对应区域（卡组→主怪区 / 额外→EX适用格）有空位。
function c17745969.spfilter2(c,e,tp,atk)
	return c:IsSetCard(0x16) and c:IsAttackBelow(atk) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 若怪兽位于卡组，则检查自己主要怪兽区是否存在空位。
		and (c:IsLocation(LOCATION_DECK) and Duel.GetMZoneCount(tp)>0
			-- 若怪兽位于额外卡组，则检查自己是否存在可供额外卡组怪兽特殊召唤的空位。
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
-- ①效果目标函数：检查并选择对方场上1只满足 spfilter1 的表侧表示怪兽作为对象，并登记特召操作信息。
function c17745969.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and c17745969.spfilter1(chkc,e,tp) end
	-- 发动前检查对方怪兽区是否存在至少1只满足条件的表侧表示怪兽。
	if chk==0 then return Duel.IsExistingTarget(c17745969.spfilter1,tp,0,LOCATION_MZONE,1,nil,e,tp) end
	-- 向操作玩家发送选择提示信息：“请选择表侧表示的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让操作玩家选择对方怪兽区1只满足条件的表侧表示怪兽作为对象。
	Duel.SelectTarget(tp,c17745969.spfilter1,tp,0,LOCATION_MZONE,1,1,nil,e,tp)
	-- 登记本次连锁的操作信息为从自己卡组·额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end
-- ①效果处理函数：确认对象仍表侧且与本效果有联系后，从卡组·额外卡组选择1只攻击力不高于对象当前攻击力的「机人」怪兽特殊召唤。
function c17745969.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 向操作玩家发送选择提示信息：“请选择要特殊召唤的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让操作玩家从卡组·额外卡组选择1只攻击力不高于对象当前攻击力的「机人」怪兽。
		local g=Duel.SelectMatchingCard(tp,c17745969.spfilter2,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,e,tp,tc:GetAttack())
		if g:GetCount()>0 then
			-- 将所选怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- ②效果对象筛选函数：筛选位于自己主要怪兽区（序号小于5）、表侧表示、可返回手卡的「机人」怪兽。
function c17745969.mvfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x16) and c:IsAbleToHand() and c:GetSequence()<5
end
-- ②效果目标函数：检查并选择本卡以外的自己主要怪兽区1只「机人」怪兽作为对象，并登记回手操作信息。（存在 YGO304 缺陷：chkc 分支缺少自身排除）
function c17745969.mvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [静态诊断YGO304-确认真实脚本缺陷] 对象转移校验 `if chkc then` 缺少 `chkc~=e:GetHandler()` 自身排除，与同函数 Duel.IsExistingTarget/Duel.SelectTarget 及卡文「这张卡以外的自己的主要怪兽区域1只『机人』怪兽」不一致。若本卡位于主要怪兽区且遭遇暗迁士等转移对象效果，将可能错误允许将对象转移至本卡自身；应补充 `and chkc~=e:GetHandler()`。
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c17745969.mvfilter(chkc) end
	-- 发动前检查除本卡自身外，自己主要怪兽区是否存在至少1只满足 mvfilter 的「机人」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c17745969.mvfilter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向操作玩家发送选择提示信息：“请选择要返回手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让操作玩家选择除本卡自身外的自己主要怪兽区1只「机人」怪兽作为对象。
	local g=Duel.SelectTarget(tp,c17745969.mvfilter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 登记本次连锁的操作信息为将所选对象卡返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果处理函数：确认对象与本效果有联系且仍归自己控制后，将其返回手卡；若成功回到手卡且本卡仍表侧并与本效果有联系，则将本卡移动到对象原先所在的怪兽区域。
function c17745969.mvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 检查对象与本效果有联系、仍由己方控制，并尝试以效果为原因将其返回手卡。
	if tc:IsRelateToEffect(e) and tc:IsControler(tp) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0
		and tc:IsLocation(LOCATION_HAND) and c:IsFaceup() and c:IsRelateToEffect(e) then
		local seq=tc:GetPreviousSequence()
		-- 将本卡移动到对象怪兽离开前所在的主要怪兽区域 seq。
		Duel.MoveSequence(c,seq)
	end
end
