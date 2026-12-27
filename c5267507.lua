--地縛神 スカーレッド・ノヴァ
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：「地缚神」怪兽在场上只能有1只表侧表示存在。
-- ②：自己·对方的主要阶段，把手卡·墓地的这张卡除外才能发动。从自己的手卡·场上（表侧表示）把1只「地缚神」怪兽或「红莲魔龙」送去墓地。那之后，可以从以下效果让1个适用。
-- ●从卡组·额外卡组把1只「地缚」怪兽特殊召唤。
-- ●从额外卡组把1只「真红莲新星龙」当作同调召唤作特殊召唤。
local s,id,o=GetID()
-- 注册卡片「地缚神 真红莲新星」的记载卡名、场上唯一限制与②的诱发即时效果。
function s.initial_effect(c)
	-- 记录本卡效果文本中记载了「红莲魔龙」(70902743)与「真红莲新星龙」(97489701)的卡名。
	aux.AddCodeList(c,70902743,97489701)
	-- ①：「地缚神」怪兽在场上只能有1只表侧表示存在。
	c:SetUniqueOnField(1,1,aux.FilterBoolFunction(Card.IsSetCard,0x1021),LOCATION_MZONE)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己·对方的主要阶段，把手卡·墓地的这张卡除外才能发动。从自己的手卡·场上（表侧表示）把1只「地缚神」怪兽或「红莲魔龙」送去墓地。那之后，可以从以下效果让1个适用。●从卡组·额外卡组把1只「地缚」怪兽特殊召唤。●从额外卡组把1只「真红莲新星龙」当作同调召唤作特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetHintTiming(0,TIMING_MAIN_END)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
end
-- ②效果的发动条件函数：限定在自己或对方的主要阶段1或主要阶段2才能发动。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否为主要阶段1或主要阶段2。
	return Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- ②效果的发动代价函数：检查并将手卡或墓地的这张卡表侧表示除外。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	-- 将这张卡以表侧表示作为发动代价除外。
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
-- 要送去墓地的卡的过滤函数：判定卡片为表侧表示（或在手卡等非表侧受限位置通过IsFaceupEx）、可以送去墓地，且为「红莲魔龙」或「地缚神」怪兽。
function s.tgfilter(c)
	return c:IsFaceupEx() and c:IsAbleToGrave() and (c:IsCode(70902743) or (c:IsSetCard(0x1021) and c:IsType(TYPE_MONSTER)))
end
-- ②效果的发动合法性检查与操作信息设置函数：chk==0时确认除自身外自己手卡·场上存在可送墓的「地缚神」怪兽或「红莲魔龙」。（注：第38行SetOperationInfo仅写了LOCATION_MZONE，与实际可从手卡·场上送墓的范围不完全一致，且未声明可选分支的CATEGORY_SPECIAL_SUMMON）。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查除这张卡自身外，自己手卡·场上是否存在至少1只满足s.tgfilter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,e:GetHandler()) end
	-- 设置操作信息：预计从自己怪兽区送1张卡去墓地（注：参数写LOCATION_MZONE不够精确，实际筛选范围是LOCATION_HAND+LOCATION_ONFIELD）。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_MZONE)
end
-- 可特殊召唤怪兽的过滤函数：检查对应位置的可用格子（卡组看主怪兽区空位，额外卡组看额外特殊召唤空位），并满足为可特召的「地缚」怪兽，或满足同调素材必选限制且可当作同调召唤特召的「真红莲新星龙」。
function s.spfilter(c,e,tp)
	-- 检查若目标在卡组，自己主要怪兽区是否至少有1个空位。
	return (c:IsLocation(LOCATION_DECK) and Duel.GetMZoneCount(tp)>0
			-- 检查若目标在额外卡组，自己场上是否有可供从额外卡组特殊召唤该怪兽的空位。
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
		and ((c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsSetCard(0x21))
			-- 或是「真红莲新星龙」(97489701)，且满足场上必须作为同调素材的效果检查（无被强制作素材的怪兽阻挡）。
			or (c:IsCode(97489701) and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL)
				and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)))
end
-- ②效果的处理函数：选自己手卡·场上1只「地缚神」怪兽或「红莲魔龙」送去墓地，若成功进入墓地且存在可特召对象，可选择是否从卡组·额外卡组特召1只「地缚」怪兽或把1只「真红莲新星龙」当作同调召唤特召。（真实脚本缺陷[YGO395]：第57行当作同调召唤特召「真红莲新星龙」前缺少spc:SetMaterial(nil)）。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示信息：请选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己从手卡·场上选择1张满足s.tgfilter条件的卡并取第一张。
	local tc=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil):GetFirst()
	-- 若选到了卡、以效果原因送去墓地成功且该卡确实位于墓地中，则继续后续判断。
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_GRAVE)
		-- 检查卡组·额外卡组是否存在至少1只满足s.spfilter条件的可特殊召唤怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,e,tp)
		-- 询问自己是否适用后续的特殊召唤效果。
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否特殊召唤？"
		-- 向自己发送选择提示信息：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让自己从卡组·额外卡组选择1只满足s.spfilter条件的怪兽并取第一张。
		local spc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
		if spc then
			if spc:IsCode(97489701) then
				-- 将选中的「真红莲新星龙」当作同调召唤表侧特殊召唤（真实脚本缺陷[YGO395]：调用前缺少spc:SetMaterial(nil)。若该「真红莲新星龙」曾被正规同调召唤过并回到额外卡组，其GetMaterial()将残留旧素材信息，可能影响依赖素材记录的效果，应在SpecialSummon前补充spc:SetMaterial(nil)）。
				if Duel.SpecialSummon(spc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then
					spc:CompleteProcedure()
				end
			else
				-- 将选中的「地缚」怪兽以通常特殊召唤方式表侧表示特殊召唤到自己场上。
				Duel.SpecialSummon(spc,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
