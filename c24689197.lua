--アロマリリス－ロザリーナ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方回合，把这张卡从手卡丢弃，以自己场上1只「芳香」怪兽为对象才能发动。自己基本分回复那只怪兽的攻击力一半的数值。
-- ②：这张卡召唤·特殊召唤的场合才能发动。从卡组把1只调整以外的「芳香」怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是植物族怪兽不能特殊召唤。
local s,id,o=GetID()
-- 注册①效果e1以及②效果的召唤·特殊召唤触发版本e2与e3
function c24689197.initial_effect(c)
	-- ①：自己·对方回合，把这张卡从手卡丢弃，以自己场上1只「芳香」怪兽为对象才能发动。自己基本分回复那只怪兽的攻击力一半的数值。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"回复基本分"
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.retg)
	e1:SetOperation(s.recop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤的场合才能发动。从卡组把1只调整以外的「芳香」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"从卡组特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- ①效果的发动代价函数：检查并丢弃手卡中的这张卡
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	-- 将手卡中的这张卡以丢弃及代价理由送去墓地
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end
-- 过滤函数：筛选表侧表示、卡名含「芳香」且攻击力大于0的怪兽
function s.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xc9) and c:GetAttack()>0
end
-- ①效果的取对象与操作信息设置函数
function s.retg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
	-- 发动前检查自己怪兽区是否存在可作为对象的表侧表示「芳香」怪兽
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家提示选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从自己怪兽区选择1只满足条件的「芳香」怪兽作为对象
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 获取刚刚选中的对象怪兽
	local tc=Duel.GetFirstTarget()
	local rec=math.ceil(tc:GetAttack()/2)
	-- 登记操作信息：回复对象怪兽攻击力一半（向上取整）的基本分
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,rec)
end
-- ①效果的结算函数：根据对象怪兽当前攻击力一半回复基本分（存在YGO402缺陷）
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	local rec=math.ceil(tc:GetAttack()/2)
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
	-- 【脚本缺陷/YGO402】e1的Operation调用Duel.Recover回复基本分（retg也已SetOperationInfo登记CATEGORY_RECOVER），但e1未调用SetCategory(CATEGORY_RECOVER)，导致依赖IsHasCategory(CATEGORY_RECOVER)的卡片效果无法正确识别该回复效果
	Duel.Recover(tp,rec,REASON_EFFECT) end
end
-- 过滤函数：筛选卡名含「芳香」、非调整且可被本效果特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xc9) and not c:IsType(TYPE_TUNER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的发动条件与操作信息设置函数
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检查自己卡组是否存在可特殊召唤的非调整「芳香」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记操作信息：从自己卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ②效果的结算函数：从卡组特殊召唤1只非调整「芳香」怪兽并施加回合自肃（存在YGO356缺陷）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷/YGO356】顶层早退return会在自己怪兽区已满时直接结束函数，跳过第70至77行的植物族特殊召唤自肃注册；按卡文「这个效果的发动后，直到回合结束时…」无论前半段是否成功特召，自肃都必须适用。应改为if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then ... end包裹特召逻辑，使自肃始终被注册
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向发动玩家提示选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1只满足条件的非调整「芳香」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
	-- 若选到了怪兽则将其以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
	-- 这个效果的发动后，直到回合结束时自己不是植物族怪兽不能特殊召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetTargetRange(1,0)
	e2:SetTarget(s.splimit)
	-- 将植物族以外不能特殊召唤的回合自肃效果注册给发动玩家
	Duel.RegisterEffect(e2,tp)
end
-- 自肃过滤函数：禁止特殊召唤植物族以外的怪兽
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_PLANT)
end
