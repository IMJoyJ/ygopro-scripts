--SPYRAL－ザ・ダブルヘリックス
-- 效果：
-- 「秘旋谍」怪兽2只
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡的卡名只要在场上·墓地存在当作「秘旋谍-花公子」使用。
-- ②：宣言卡的种类（怪兽·魔法·陷阱）才能发动。对方卡组最上面的卡给双方确认，宣言的种类的卡的场合，从自己的卡组·墓地选1只「秘旋谍」怪兽加入手卡或在作为这张卡所连接区的自己场上特殊召唤。
function c1322368.initial_effect(c)
	c:EnableReviveLimit()
	-- 连接召唤手续：「秘旋谍」怪兽2只。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0xee),2,2)
	-- ①：这张卡的卡名只要在场上·墓地存在当作「秘旋谍-花公子」（41091257）使用。
	aux.EnableChangeCode(c,41091257,LOCATION_MZONE+LOCATION_GRAVE)
	-- ②：宣言卡的种类（怪兽·魔法·陷阱）才能发动。对方卡组最上面的卡给双方确认，宣言的种类的卡的场合，从自己的卡组·墓地选1只「秘旋谍」怪兽加入手卡或在作为这张卡所连接区的自己场上特殊召唤。（缺陷：e2:SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏标了CATEGORY_TOHAND，详见第48行）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(1322368,0))  --"宣言卡的种类"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,1322368)
	e2:SetTarget(c1322368.sptg)
	e2:SetOperation(c1322368.spop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选卡名带有「秘旋谍」（0xee）的怪兽，且满足可加入手卡或存在连接区可特殊召唤其中之一。
function c1322368.spfilter(c,e,tp,zone)
	return c:IsSetCard(0xee) and c:IsType(TYPE_MONSTER) and (c:IsAbleToHand() or (zone~=0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)))
end
-- ②效果的target函数：检查发动条件，宣言卡的种类并登记操作信息。
function c1322368.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local zone=e:GetHandler():GetLinkedZone()
	-- 发动时检查对方（1-tp）卡组是否至少有1张卡。
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>0
		-- 发动时检查自己卡组·墓地是否存在至少1只满足spfilter条件的「秘旋谍」怪兽。
		and Duel.IsExistingMatchingCard(c1322368.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp,zone) end
	-- 向玩家提示“请选择一个种类”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CARDTYPE)  --"请选择一个种类"
	-- 让玩家宣言卡的种类（怪兽/魔法/陷阱）并存入效果Label供处理时比对。
	e:SetLabel(Duel.AnnounceType(tp))
	-- 向引擎声明本次效果可能从自己卡组·墓地执行CATEGORY_SPECIAL_SUMMON操作（注：此处未同时声明CATEGORY_TOHAND及CATEGORY_SEARCH）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ②效果的处理函数：确认对方卡组最上面的卡，若种类与宣言一致则从自己卡组·墓地选1只「秘旋谍」怪兽特殊召唤至连接区或加入手卡。
function c1322368.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认对方卡组有卡，若对方卡组为空则直接结束处理。
	if Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)==0 then return end
	-- 公开确认对方（1-tp）卡组最上方的1张卡。
	Duel.ConfirmDecktop(1-tp,1)
	-- 获取对方卡组最上方1张卡组成的卡片组。
	local g=Duel.GetDecktopGroup(1-tp,1)
	local tc=g:GetFirst()
	local opt=e:GetLabel()
	if (opt==0 and tc:IsType(TYPE_MONSTER)) or (opt==1 and tc:IsType(TYPE_SPELL)) or (opt==2 and tc:IsType(TYPE_TRAP)) then
		local zone=e:GetHandler():GetLinkedZone(tp)
		-- 向玩家提示“请选择要操作的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
		-- 受王家长眠之谷限制过滤后，让玩家从自己卡组·墓地选择1只符合条件的「秘旋谍」怪兽。
		local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c1322368.spfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp,zone)
		local sc=sg:GetFirst()
		if sc then
			if zone~=0 and sc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
				-- 当存在连接区且所选怪兽可特殊召唤时，若该怪兽无法加入手卡或玩家在选项中选择特殊召唤（1152），则走特殊召唤分支。
				and (not sc:IsAbleToHand() or Duel.SelectOption(tp,1190,1152)==1) then
				-- 将选中的怪兽sc以表侧表示（POS_FACEUP）特殊召唤到自己场上作为这张卡连接区的区域（zone）。
				Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP,zone)
			else
				-- 【脚本缺陷/YGO402】Operation在此调用Duel.SendtoHand将选中的怪兽加入手卡（与卡文一致），但第13行e2:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏标了CATEGORY_TOHAND（以及涉及卡组检索的CATEGORY_SEARCH）。这会导致依赖分类检测的效果（如灰流丽/相关免疫或AI与提示系统）无法正确识别本效果包含加入手卡操作，应补全CATEGORY_TOHAND+CATEGORY_SEARCH。
				Duel.SendtoHand(sc,nil,REASON_EFFECT)
				-- 将通过效果加入手卡的怪兽sc向对方（1-tp）公开确认。
				Duel.ConfirmCards(1-tp,sc)
			end
		end
	end
end
