--ゴーティスの朧キーフ
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：场上有鱼族怪兽存在的场合才能发动。这张卡从手卡特殊召唤。
-- ②：对方场上有怪兽特殊召唤的场合，以那之内的1只怪兽和自己的除外状态的1只6星以下的鱼族怪兽为对象才能发动。作为对象的对方怪兽和这张卡除外，作为对象的自己怪兽特殊召唤。
-- ③：这张卡被除外的下个回合的准备阶段才能发动。除外状态的这张卡特殊召唤。
local s,id,o=GetID()
-- 注册卡片的4个效果：e1 为手卡起动特召①效果，e2 为对方特召时触发的②效果（自身与对方怪兽除外并特召除外区鱼族），e3 为记录自身被除外回合的辅助永续效果，e4 为下回合准备阶段从除外区特召自身的③效果。【注意】第37行 e4 的 SetDescription 存在真实缺陷，误用了 aux.Stringid(id,1)。
function s.initial_effect(c)
	-- ①：场上有鱼族怪兽存在的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"这张卡从手卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：对方场上有怪兽特殊召唤的场合，以那之内的1只怪兽和自己的除外状态的1只6星以下的鱼族怪兽为对象才能发动。作为对象的对方怪兽和这张卡除外，作为对象的自己怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"除外对方怪兽"
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.rmcon)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
	-- ③：这张卡被除外的下个回合的准备阶段才能发动。（通过不入连锁的单一事件监听自身被除外，记录当前回合数并添加持续到下回合结束的标记，供 e4 判定触发时机）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_REMOVE)
	e3:SetOperation(s.spreg)
	c:RegisterEffect(e3)
	-- ③：这张卡被除外的下个回合的准备阶段才能发动。除外状态的这张卡特殊召唤。【注意】e4:SetDescription 误写了 aux.Stringid(id,1)，应为 aux.Stringid(id,2)。
	local e4=Effect.CreateEffect(c)
	-- 【脚本缺陷/YGO261 确认】e4 是效果③（准备阶段从除外区特召自身），但误复制了 e2 的描述索引 aux.Stringid(id,1)（"除外对方怪兽"），而 CDB 中实际对应③效果的文本槽 idx=2（str3="除外状态的这张卡特殊召唤"）未被引用；导致客户端提示/发动③效果时显示错误效果文本，应改为 e4:SetDescription(aux.Stringid(id,2))。
	e4:SetDescription(aux.Stringid(id,1))  --"除外对方怪兽"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetRange(LOCATION_REMOVED)
	e4:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e4:SetCountLimit(1,id+o*2)
	e4:SetCondition(s.spcon1)
	e4:SetTarget(s.sptg1)
	e4:SetOperation(s.spop1)
	e4:SetLabelObject(e3)
	c:RegisterEffect(e4)
end
-- 定义鱼族怪兽筛选函数 s.cfilter：判断卡片 c 是否为表侧表示的鱼族怪兽。
function s.cfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_FISH)
end
-- 定义①效果的发动条件函数 s.spcon：检查双方怪兽区是否存在满足 s.cfilter 的怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己或对方场上的怪兽区域中是否存在至少1只表侧表示的鱼族怪兽。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
-- 定义①效果的发动检查函数 s.sptg：在 chk==0 时确认自己怪兽区有空位且这张卡可以从手卡被此效果特殊召唤，并登记特召操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上的怪兽区域是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记操作信息：声明本效果将特殊召唤这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数 s.spop：获取自身卡片，若仍与效果保持联系，则以表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡从手卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的除外区特召对象筛选函数 s.spfilter1：判定卡片是否为表侧表示、6星以下、鱼族且可被此效果特殊召唤的怪兽。
function s.spfilter1(c,e,tp)
	return c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsLevelBelow(6) and c:IsRace(RACE_FISH)
end
-- 定义②效果的对方怪兽除外对象筛选函数 s.rmfilter：判定卡片是否位于对方怪兽区、可被除外且可成为本效果的对象。
function s.rmfilter(c,tp,e)
	return c:IsLocation(LOCATION_MZONE) and c:IsControler(1-tp) and c:IsAbleToRemove() and c:IsCanBeEffectTarget(e)
end
-- 定义②效果的发动条件函数 s.rmcon：检查本次特殊召唤事件组 eg 中是否存在控制者为对方的怪兽。
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsControler,1,nil,1-tp)
end
-- 定义②效果的目标选择函数 s.rmtg：过滤出 eg 中可成为对象的对方怪兽；发动检查时确认存在合法对方怪兽、自身可被除外、自身离场后自己怪兽区有空位，且自己除外区存在可作为对象的6星以下鱼族怪兽。
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local g=eg:Filter(s.rmfilter,nil,tp,e)
	if chkc then return g:IsContains(chkc) end
	local c=e:GetHandler()
	-- 在 chk==0 时检查事件组中有合法对方怪兽、自身可被除外，且计算这张卡离场后自己怪兽区是否至少有1个空位。
	if chk==0 then return #g>0 and c:IsAbleToRemove() and Duel.GetMZoneCount(tp,c)>0
		-- 同时检查自己除外状态中是否存在至少1只可成为对象且满足 s.spfilter1 的6星以下鱼族怪兽。
		and Duel.IsExistingTarget(s.spfilter1,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
	local tg=g:Clone()
	if #g>1 then
		-- 向自己发送选择提示信息：“请选择要除外的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		tg=g:Select(tp,1,1,nil)
	end
	-- 将选中的对方怪兽 tg 设置为当前连锁的对象。
	Duel.SetTargetCard(tg)
	tg:AddCard(c)
	-- 登记操作信息：声明本效果将除外包含这张卡与所选对方怪兽的卡片组 tg。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,tg,#tg,0,0)
	-- 向自己发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己除外状态中选择1只6星以下鱼族怪兽作为另一个对象并记录为 g2。
	local g2=Duel.SelectTarget(tp,s.spfilter1,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 登记操作信息：声明本效果将特殊召唤所选的除外状态怪兽 g2。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g2,1,0,0)
end
-- 定义②效果的处理函数 s.rmop：通过 GetOperationInfo 取回要除外的对方怪兽 rc 与要特召的自己怪兽 sc；若 rc 与自身均保持联系且可除外，则将两者同时表侧除外，成功除外2张且 sc 仍保持联系时特殊召唤 sc。
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁的操作信息中取出先前登记的除外目标组 tg1。
	local res1,tg1=Duel.GetOperationInfo(0,CATEGORY_REMOVE)
	-- 从当前连锁的操作信息中取出先前登记的特殊召唤目标组 tg2。
	local res2,tg2=Duel.GetOperationInfo(0,CATEGORY_SPECIAL_SUMMON)
	local c=e:GetHandler()
	-- 从除外目标组 tg1 中排除这张卡自身，取出作为对象的对方怪兽 rc。
	local rc=tg1:Filter(aux.TRUE,c):GetFirst()
	local sc=tg2:GetFirst()
	if rc:IsRelateToEffect(e) and rc:IsControler(1-tp) and rc:IsAbleToRemove()
		and c:IsRelateToEffect(e) and c:IsAbleToRemove() then
		local rg=Group.FromCards(c,rc)
		-- 将这张卡与对方怪兽 rc 一同以表侧表示效果除外；若成功除外恰好2张且 sc 仍与效果保持联系，则进入后续特召分支。
		if Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)==2 and sc:IsRelateToEffect(e) then
			-- 将作为对象的自己除外状态的鱼族怪兽 sc 以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 定义③效果的辅助登记函数 s.spreg：当这张卡被除外时记录当前回合数到 label，并给自己注册持续2个回合结束阶段（即跨过当前回合到下个回合）的标记。
function s.spreg(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前的决斗回合数并存入局部变量 ct。
	local ct=Duel.GetTurnCount()
	e:SetLabel(ct)
	e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,2)
end
-- 定义③效果的发动条件函数 s.spcon1：判断当前回合数与被除外回合不同（即已进入下个回合），且自身仍保留标记。
function s.spcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 校验 e3 记录的被除外回合号不等于当前回合号，并且这张卡的 id 标记效果仍然存在。
	return e:GetLabelObject():GetLabel()~=Duel.GetTurnCount() and e:GetHandler():GetFlagEffect(id)>0
end
-- 定义③效果的发动检查函数 s.sptg1：在 chk==0 时检查自己怪兽区是否有空位且除外状态的这张卡是否可以被此效果特殊召唤。
function s.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己场上的怪兽区域是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记操作信息：声明本效果将特殊召唤除外状态的这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 定义③效果的处理函数 s.spop1：若这张卡仍与效果保持联系，则将其从除外区以表侧表示特殊召唤到自己场上。
function s.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将除外状态的这张卡以表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
