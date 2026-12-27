--Yum☆Yum☆ヤミーズ
-- 效果：
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：每次自己场上有「味美喵」怪兽2只以上同时特殊召唤，自己回复500基本分，对方支付500基本分。
-- ②：支付500基本分，以包含「味美喵★点心抓取猫」的场上2只表侧表示怪兽为对象才能发动。那2只送去墓地，从额外卡组把1只「味美喵」同调怪兽当作同调召唤作特殊召唤。
-- ③：对方把效果发动的场合，支付100基本分才能发动。进行1只「味美喵」连接怪兽的连接召唤。
local s,id,o=GetID()
-- 初始化卡片效果：登记记载卡名「味美喵★点心抓取猫」，注册永续魔法发动效果e1、以及①②③三个效果（其中这个卡名的②③的效果1回合各能使用1次）。
function s.initial_effect(c)
	-- 登记卡文记载的卡名「味美喵★点心抓取猫」(30581601)，供相关检索与卡名关联判定使用。
	aux.AddCodeList(c,30581601)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：每次自己场上有「味美喵」怪兽2只以上同时特殊召唤，自己回复500基本分，对方支付500基本分。
	local e2=Effect.CreateEffect(c)
	-- 【冗余设置/Info YGO402】e2 为不入连锁的 EFFECT_TYPE_CONTINUOUS 效果，SetCategory 仅用于入连锁效果的分类判定（如连锁检测），在此处多余；但不影响实际回复与对方支付LP的结算。
	e2:SetCategory(CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.lpcon)
	e2:SetOperation(s.lpop)
	c:RegisterEffect(e2)
	-- ②：支付500基本分，以包含「味美喵★点心抓取猫」的场上2只表侧表示怪兽为对象才能发动。那2只送去墓地，从额外卡组把1只「味美喵」同调怪兽当作同调召唤作特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))  --"同调召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,id)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	-- ③：对方把效果发动的场合，支付100基本分才能发动。进行1只「味美喵」连接怪兽的连接召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"连接召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.spcon2)
	e4:SetCost(s.spcost2)
	e4:SetTarget(s.sptg2)
	e4:SetOperation(s.spop2)
	c:RegisterEffect(e4)
end
-- 过滤函数：判断卡片是否为自己场上表侧表示的「味美喵」(0x1ca)怪兽。
function s.cfilter(c,tp)
	return c:IsControler(tp) and c:IsSetCard(0x1ca) and c:IsFaceup()
end
-- ①效果的发动条件：检查本次特殊召唤事件组 eg 中是否同时存在2只以上自己场上表侧表示的「味美喵」怪兽。
function s.lpcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,2,nil,tp)
end
-- ①效果的处理函数：提示发动卡片后，自己回复500基本分，若实际回复值不为0且对方LP不少于500，则让对方支付500基本分。
function s.lpop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方玩家弹出本卡(56870908)的卡片提示动画，表明不入连锁的①效果正在适用。
	Duel.Hint(HINT_CARD,0,id)
	-- 使自己回复500基本分（视为效果回复），并检查实际回复量不为0且对方当前基本分大于等于500。
	if Duel.Recover(tp,500,REASON_EFFECT)~=0 and Duel.GetLP(1-tp)>=500 then
		-- 让对方支付500基本分。
		Duel.PayLPCost(1-tp,500)
	end
end
-- ②效果的发动代价函数：检查并在发动时支付500基本分。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前校验自己是否能够支付500基本分。
	if chk==0 then return Duel.CheckLPCost(tp,500) end
	-- 支付500基本分作为②效果的发动代价。
	Duel.PayLPCost(tp,500)
end
-- 过滤函数：判断卡片是否为表侧表示、可成为本效果对象且能送去墓地的怪兽。
function s.tgfilter(c,e)
	return c:IsFaceup() and c:IsCanBeEffectTarget(e) and c:IsAbleToGrave()
end
-- 子集组合校验函数：要求选出的2只怪兽中包含「味美喵★点心抓取猫」(30581601)，且它们离场后额外卡组存在满足条件的「味美喵」同调怪兽可作同调召唤特殊召唤。
function s.fselect(g,e,tp)
	return g:IsExists(Card.IsCode,1,nil,30581601)
		-- 检查自己额外卡组中是否存在至少1只在所选2只怪兽离场后可被当作同调召唤特殊召唤的「味美喵」同调怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,g)
end
-- 过滤函数：判断是否为可从额外卡组当作同调召唤特殊召唤、且目标离场后存在可用额外怪兽区格子的「味美喵」同调怪兽。
function s.spfilter(c,e,tp,sg)
	return c:IsSetCard(0x1ca) and c:IsType(TYPE_SYNCHRO) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		-- 计算并检查所选卡片组离场后，自己场上是否有足够供额外卡组同调怪兽出场的格子。
		and Duel.GetLocationCountFromEx(tp,tp,sg,c)>0
end
-- ②效果的发动对象校验与选择（前半部分）：禁止转对象校验(if chkc then return false)，获取双方场上符合条件的表侧表示怪兽并检验能否选出满足条件的2只组合及素材限制。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取双方主要怪兽区与额外怪兽区中所有表侧表示、可成为对象且能送去墓地的怪兽组。
	local rg=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,e)
	if chk==0 then return rg:CheckSubGroup(s.fselect,2,2,e,tp)
		-- 检查是否存在「必须作为同调素材」的全局限制影响（当前无固定素材，传入 nil 检查是否有卡强制必须成为同调素材）。
		and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL)
	end
	-- 向自己发送「请选择要送去墓地的卡」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=rg:SelectSubGroup(tp,s.fselect,false,2,2,e,tp)
	-- 将选出的2只怪兽设定为当前连锁的取对象卡片。
	Duel.SetTargetCard(sg)
	-- 登记操作信息：本效果将把所选的2只对象怪兽送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,sg,2,0,0)
	-- 登记操作信息：本效果将从自己额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果的处理函数：确认2只对象仍与连锁关联后将其送去墓地，若2只全部成功入墓且通过同调素材限制检查，则从额外卡组选择1只「味美喵」同调怪兽当作同调召唤作特殊召唤并完成正规召唤程序。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中仍与本效果保持关联的全部对象卡。
	local tg=Duel.GetTargetsRelateToChain()
	if tg:GetCount()~=2 then return end
	-- 将对象2只怪兽以效果送去墓地，确认实际送墓数量为2、2只都在墓地且满足同调素材限制检查。
	if Duel.SendtoGrave(tg,REASON_EFFECT)==2 and tg:IsExists(Card.IsLocation,2,nil,LOCATION_GRAVE) and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL) then
		-- 向自己发送「请选择要特殊召唤的卡」的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己额外卡组选择1只可当作同调召唤特殊召唤的「味美喵」同调怪兽（由于前面2只已离场，格子参数传入 nil）。
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
		local tc=g:GetFirst()
		if tc then
			tc:SetMaterial(nil)
			-- 将该「味美喵」同调怪兽以同调召唤方式表侧特殊召唤到自己场上，并在成功时执行 CompleteProcedure() 完成正规召唤程序。
			if Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then
				tc:CompleteProcedure()
			end
		end
	end
end
-- ③效果的发动条件：检查本次连锁发动效果的玩家是否为对方(1-tp)。
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
-- ③效果的发动代价函数：检查并在发动时支付100基本分。
function s.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前校验自己是否能够支付100基本分。
	if chk==0 then return Duel.CheckLPCost(tp,100) end
	-- 支付100基本分作为③效果的发动代价。
	Duel.PayLPCost(tp,100)
end
-- 过滤函数：判断是否为当前可以进行连接召唤的「味美喵」连接怪兽。
function s.spfilter2(c)
	return c:IsLinkSummonable(nil) and c:IsSetCard(0x1ca)
end
-- ③效果的发动对象函数：检查额外卡组是否存在可连接召唤的「味美喵」怪兽，并登记特殊召唤操作信息。
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己额外卡组中是否存在当前可进行连接召唤的「味美喵」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_EXTRA,0,1,nil) end
	-- 登记操作信息：本效果将从自己额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ③效果的处理函数：从额外卡组选择1只可连接召唤的「味美喵」连接怪兽并执行连接召唤。
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送「请选择要特殊召唤的卡」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己额外卡组选择1只满足连接召唤条件的「味美喵」怪兽并取得该卡。
	local tc=Duel.SelectMatchingCard(tp,s.spfilter2,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
	-- 若存在所选怪兽，则由自己对其执行连接召唤（使用当前场上的合法素材）。
	if tc then Duel.LinkSummon(tp,tc,nil) end
end
