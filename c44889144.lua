--リブロマンサー・インターフェア
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：对方把魔法·陷阱·怪兽的效果发动时，以自己场上1只「书灵师」仪式怪兽为对象才能发动。那只怪兽回到持有者手卡，那个发动的效果无效。那之后，可以从自己的手卡·墓地选1只「书灵师」怪兽特殊召唤。
local s,id,o=GetID()
-- 注册通常陷阱「书灵师介入」的发动效果 e1（卡名1回合只能发动1张，使用 EFFECT_COUNT_CODE_OATH；但存在 YGO265 缺陷，未声明 CATEGORY_GRAVE_SPSUMMON 且 target 未标注 LOCATION_GRAVE 的特召操作信息）
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：对方把魔法·陷阱·怪兽的效果发动时，以自己场上1只「书灵师」仪式怪兽为对象才能发动。那只怪兽回到持有者手卡，那个发动的效果无效。那之后，可以从自己的手卡·墓地选1只「书灵师」怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_DISABLE+CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.f2hcon)
	e1:SetTarget(s.f2htg)
	e1:SetOperation(s.f2hop)
	c:RegisterEffect(e1)
end
-- 发动条件：对方玩家发动了魔法·陷阱·怪兽的效果，且该连锁效果可以被无效
function s.f2hcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前连锁效果的发动玩家不是自己且该效果处于可被无效的状态
	return ep~=tp and Duel.IsChainDisablable(ev)
end
-- 筛选自己场上表侧表示、属于「书灵师」字段的仪式怪兽且能够返回手卡
function s.f2hfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x17c) and c:IsType(TYPE_RITUAL) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 取对象检查与登记：选择自己场上1只「书灵师」仪式怪兽为对象，登记返回手卡与无效效果的操作信息（缺陷：未同时登记包含墓地的特殊召唤操作信息）
function s.f2htg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.f2hfilter(chkc) end
	-- 检查自己怪兽区域是否存在可作为对象的「书灵师」仪式怪兽
	if chk==0 then return Duel.IsExistingTarget(s.f2hfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示发动方选择要返回手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家从自己怪兽区域选择1只「书灵师」仪式怪兽作为本效果对象
	local g=Duel.SelectTarget(tp,s.f2hfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记将对象怪兽返回手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,#g,0,0)
	-- 登记将对方发动的该连锁效果无效的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- 筛选可被本效果通常特殊召唤的「书灵师」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x17c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果处理：将对象怪兽弹回手卡并确认已回到手卡后无效对方效果，若怪兽区有空位且手卡·墓地有可特召且不受王家长眠之谷影响的「书灵师」怪兽，可选择是否特殊召唤其中1只
function s.f2hop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 检查对象怪兽仍与本效果相关联，并将其以效果原因返回手卡
	if tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0
		-- 确认对象怪兽确实已回到手卡后，使对方的连锁效果 ev 无效
		and tc:IsLocation(LOCATION_HAND) and Duel.NegateEffect(ev)
		-- 检查自己主要怪兽区域是否至少有1个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡或墓地是否存在可特殊召唤且不受王家长眠之谷限制的「书灵师」怪兽
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
		-- 询问玩家是否要从手卡·墓地特殊召唤1只「书灵师」怪兽
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否选1只「书灵师」怪兽特殊召唤？"
		-- 提示发动方选择要特殊召唤的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从自己手卡或墓地选择1只符合条件（含 NecroValleyFilter 校验）的「书灵师」怪兽
		local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
		if #sg>0 then
			-- 【真实脚本缺陷·YGO265】此处执行非取对象从手卡·墓地特殊召唤怪兽，但 e1:SetCategory 缺少 CATEGORY_GRAVE_SPSUMMON 且 s.f2htg 未标注含 LOCATION_GRAVE 的 CATEGORY_SPECIAL_SUMMON 操作信息；据官方 FAQ fid=23215，只要文本包含从墓地特召怪兽（不论发动时墓地是否有怪兽）均属可被《屋敷童》连锁的效果，当前写法会导致《屋敷童》《闭锁世界的冥神》无法连锁；应在 SetCategory 补上 CATEGORY_GRAVE_SPSUMMON 并在 f2htg 补充 SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
