--香水戦術
local s,id,o=GetID()
if not CATEGORY_DECK_SPSUMMON then
	CATEGORY_DECK_SPSUMMON=0x800000000
end
-- 初始化卡片效果：注册本卡的发动以及①、②效果
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，宣言1个融合·同调·超量·连接怪兽以外的卡名才能发动。自己卡组最上面的卡翻开确认。那是宣言的卡的场合，若为怪兽则可以特殊召唤，若为魔法·陷阱卡则可以在自己场上盖放。不是的场合，这张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_SSET+CATEGORY_DECK_SPSUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.dptg)
	e2:SetOperation(s.dpop)
	c:RegisterEffect(e2)
	-- ②：这张卡被效果破坏的场合才能发动。从自己的卡组·墓地把1只「鹰身」怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- ①效果的发动准备：检查卡组是否有卡，让玩家宣言1个非额外卡组怪兽的卡名并记录为目标参数
function s.dptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否至少有1张卡
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 end
	-- 向自己发送「请宣言一个卡名」的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)  --"请宣言一个卡名"
	getmetatable(e:GetHandler()).announce_filter={TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK,OPCODE_ISTYPE,OPCODE_NOT}
	-- 让玩家按照排除融合·同调·超量·连接怪兽的过滤条件宣言1个卡名
	local ac=Duel.AnnounceCard(tp,table.unpack(getmetatable(e:GetHandler()).announce_filter))
	-- 将宣言的卡名编号设置为当前连锁的对象参数
	Duel.SetTargetParam(ac)
	-- 登记宣言卡名的操作信息
	Duel.SetOperationInfo(0,CATEGORY_ANNOUNCE,nil,0,tp,0)
end
-- ①效果的效果处理：翻开自己卡组最上方1张卡确认，命中宣言卡名时可选择特召怪兽或盖放魔陷，未命中则破坏自身
function s.dpop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若此时自己卡组数量为0则终止效果处理
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)==0 then return end
	-- 翻开并确认自己卡组最上方的1张卡
	Duel.ConfirmDecktop(tp,1)
	-- 获取自己卡组最上方1张卡组成的卡片组
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	-- 从当前连锁信息中获取发动时宣言的卡名编号
	local ac=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	if tc:IsCode(ac) then
		if tc:IsType(TYPE_MONSTER)
			and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
			-- 检查自己怪兽区是否有可用空位
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 询问自己是否要将翻开的怪兽特殊召唤
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			-- 中断当前效果，使特殊召唤怪兽与翻卡确认视为不同时处理
			Duel.BreakEffect()
			-- 将翻开的怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		elseif tc:IsType(TYPE_SPELL+TYPE_TRAP) and tc:IsSSetable()
			-- 询问自己是否要将翻开的魔法·陷阱卡盖放
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			-- 中断当前效果，使盖放魔陷与翻卡确认视为不同时处理
			Duel.BreakEffect()
			-- 将翻开的魔法·陷阱卡盖放到自己场上
			Duel.SSet(tp,tc)
		end
	else
		-- 翻开的卡不是宣言的卡时，以效果破坏这张卡自身
		Duel.Destroy(c,REASON_EFFECT)
	end
end
-- ②效果的发动条件判断：确认这张卡是否因效果被破坏
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT)
end
-- ②效果的怪兽过滤条件：可以特殊召唤的「鹰身」怪兽
function s.rfilter(c,e,tp)
	return c:IsSetCard(0x64) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标检查与信息登记：确认自己怪兽区有空位且卡组·墓地存在可特召的「鹰身」怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否有可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组或墓地是否存在可特殊召唤的「鹰身」怪兽
		and Duel.IsExistingMatchingCard(s.rfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记从自己卡组·墓地特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ②效果的效果处理：从自己卡组·墓地选1只「鹰身」怪兽表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 再次确认自己怪兽区有可用空位，若无空位则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送「请选择要特殊召唤的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组·墓地选择1只不受王家长眠之谷影响的「鹰身」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 将选择的「鹰身」怪兽以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
end
