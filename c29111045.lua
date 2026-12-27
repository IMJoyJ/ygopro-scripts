--百鬼羅刹大収監
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把自己场上1只怪兽解放才能发动。从卡组把1只「哥布林」怪兽特殊召唤。这个效果特殊召唤的怪兽在这个回合不能攻击。
-- ②：自己或对方的怪兽的攻击宣言时，把墓地的这张卡除外，把自己场上的「哥布林」超量怪兽的超量素材任意数量取除才能发动。对方场上的全部怪兽的攻击力直到回合结束时下降取除数量×1000。
local s,id,o=GetID()
-- 初始化卡片脚本，注册①从卡组特召「哥布林」怪兽的发动效果e1，以及②在攻击宣言时从墓地除外并取除超量素材降低对方全员攻击力的诱发效果e2
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：把自己场上1只怪兽解放才能发动。从卡组把1只「哥布林」怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：自己或对方的怪兽的攻击宣言时，把墓地的这张卡除外，把自己场上的「哥布林」超量怪兽的超量素材任意数量取除才能发动。对方场上的全部怪兽的攻击力直到回合结束时下降取除数量×1000。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"攻击力下降"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.atkcost)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end
-- 定义①效果的发动代价：检查并选择解放自己场上1只解放后能腾出怪兽区空位的怪兽
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1只满足s.costfilter的可解放怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,s.costfilter,1,nil,tp) end
	-- 让玩家从自己场上选择1只满足s.costfilter的怪兽
	local g=Duel.SelectReleaseGroup(tp,s.costfilter,1,1,nil,tp)
	-- 以代价原因解放所选怪兽
	Duel.Release(g,REASON_COST)
end
-- 定义解放怪兽的过滤条件：确认解放该怪兽后自己怪兽区至少有1个空位
function s.costfilter(c,tp)
	-- 检查解放卡片c后自己场上可用怪兽区数量是否大于0
	return Duel.GetMZoneCount(tp,c)>0
end
-- 定义特召怪兽的过滤条件：卡名含有「哥布林」(0xac)且能以通常条件特殊召唤
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xac) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义①效果的发动检查与目标信息：检查卡组是否存在可特召的「哥布林」怪兽并登记特殊召唤操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1只满足s.spfilter的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记当前连锁的特殊召唤操作信息（预计从自己卡组特召1只怪兽）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果的处理逻辑：确认怪兽区有空位后从卡组选择1只「哥布林」怪兽特殊召唤，并赋予其这个回合不能攻击的限制
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己怪兽区是否仍有空位，若无空位则中断处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择特殊召唤卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己卡组选择1只满足s.spfilter的怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 若存在所选怪兽则尝试分步将其表侧表示特殊召唤到自己场上
	if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 这个效果特殊召唤的怪兽在这个回合不能攻击。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
	-- 完成分步特殊召唤流程并触发相关时点
	Duel.SpecialSummonComplete()
end
-- 定义己方「哥布林」超量怪兽的过滤条件：表侧表示、卡名含「哥布林」(0xac)且为超量怪兽
function s.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xac) and c:IsType(TYPE_XYZ)
end
-- 定义②效果的发动代价：收集自己场上「哥布林」超量怪兽的全部超量素材，除外墓地的这张卡后选择至少1个素材送墓并记录取除数量，再手动触发去素材事件（但第90行存在漏发全局EVENT_DETACH_MATERIAL的真实缺陷）
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己场上满足s.atkfilter条件的「哥布林」超量怪兽卡片组
	local mg=Duel.GetMatchingGroup(s.atkfilter,tp,LOCATION_MZONE,0,nil)
	local xg=Group.FromCards()
	local cg=Group.FromCards()
	-- 遍历自己场上的「哥布林」超量怪兽以收集持有素材的怪兽及素材卡组
	for tc in aux.Next(mg) do
		local og=tc:GetOverlayGroup()
		if og:GetCount()>0 then
			cg:AddCard(tc)
			-- 遍历当前超量怪兽持有的所有超量素材并加入候选组xg
			for oc in aux.Next(og) do
				xg:AddCard(oc)
			end
		end
	end
	-- 发动检查：确认场上存在可取除的超量素材，且墓地的这张卡可以作为代价除外
	if chk==0 then return xg:GetCount()>0 and aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk) end
	-- 执行aux.bfgcost，将墓地的这张卡以代价原因表侧表示除外
	aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 让玩家从候选超量素材组xg中任意选择1张以上要取除的素材
	local sg=xg:FilterSelect(tp,aux.TRUE,1,xg:GetCount(),nil)
	local tg=Group.CreateGroup()
	-- 遍历持有素材的「哥布林」超量怪兽以找出本次被取除素材的怪兽
	for tc in aux.Next(cg) do
		local vg=tc:GetOverlayGroup()
		-- 遍历玩家选择要取除的素材卡，判断其是否属于当前超量怪兽
		for c in aux.Next(sg) do
			if vg:IsContains(c) then
				tg:AddCard(tc)
				break
			end
		end
	end
	-- 将选中的超量素材以代价原因送去墓地，并记录实际送墓数量
	local at=Duel.SendtoGrave(sg,REASON_COST)
	-- 遍历本次被取除过素材的「哥布林」超量怪兽，逐一触发去素材单体事件
	for tc in aux.Next(tg) do
		-- 【脚本缺陷 YGO365】手动补发单体事件 Duel.RaiseSingleEvent(tc,EVENT_DETACH_MATERIAL,e,0,0,0,0)，但缺少配套的全局事件 Duel.RaiseEvent(tg,EVENT_DETACH_MATERIAL,...)；ocgcore 正规去素材流程（operations.cpp）会在 GLOBALFLAG_DETACH_EVENT 下同时触发单体事件和全局事件，漏发全局事件会导致监听全局去除超量素材时点的其他效果无法触发，且原因/玩家参数均被写死为0。正确思路：在循环后补充 Duel.RaiseEvent(tg,EVENT_DETACH_MATERIAL,e,REASON_COST,tp,0,0) 并完善参数。
		Duel.RaiseSingleEvent(tc,EVENT_DETACH_MATERIAL,e,0,0,0,0)
	end
	e:SetLabel(at)
end
-- 定义②效果的发动检查：确认对方场上存在表侧表示怪兽
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方场上是否存在至少1只表侧表示怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
-- 定义②效果的处理逻辑：按记录的取除素材数量×1000，使对方场上全部表侧表示怪兽的攻击力直到回合结束时下降
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local atk=e:GetLabel()*1000
	-- 获取对方场上所有表侧表示怪兽卡片组
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	-- 遍历对方场上所有表侧表示怪兽并逐一施加下降攻击力的效果
	for tc in aux.Next(g) do
		-- 对方场上的全部怪兽的攻击力直到回合结束时下降取除数量×1000。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(-atk)
		tc:RegisterEffect(e1)
	end
end
