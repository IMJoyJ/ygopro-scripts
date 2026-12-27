--花札衛－柳に小野道風－
-- 效果：
-- 这张卡不能通常召唤。把「花札卫-柳间小野道风-」以外的自己场上1只11星「花札卫」怪兽解放的场合可以特殊召唤。
-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以把那只怪兽特殊召唤。不是的场合，那张卡送去墓地。
-- ②：把场上的这张卡作为同调素材的场合，可以把包含这张卡的全部同调素材怪兽当作2星怪兽使用。
function c89818984.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把「花札卫-柳间小野道风-」以外的自己场上1只11星「花札卫」怪兽解放的场合可以特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetCondition(c89818984.hspcon)
	e1:SetTarget(c89818984.hsptg)
	e1:SetOperation(c89818984.hspop)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤成功的场合发动。自己从卡组抽1张，给双方确认。那是「花札卫」怪兽的场合，可以把那只怪兽特殊召唤。不是的场合，那张卡送去墓地。（注意：e2:SetCategory缺少CATEGORY_TOGRAVE，详见第27条注释）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(89818984,0))  --"抽1张卡并给双方确认"
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetTarget(c89818984.target)
	e2:SetOperation(c89818984.operation)
	c:RegisterEffect(e2)
	-- ②：把场上的这张卡作为同调素材的场合，可以把包含这张卡的全部同调素材怪兽当作2星怪兽使用。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_SYNCHRO_MATERIAL_CUSTOM)
	e3:SetTarget(c89818984.syntg)
	e3:SetValue(1)
	e3:SetOperation(c89818984.synop)
	c:RegisterEffect(e3)
	-- 辅助标记效果：在怪兽区存在时赋予自身卡号89818984的效果标识，供相关卡片检测。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetCode(89818984)
	e4:SetRange(LOCATION_MZONE)
	c:RegisterEffect(e4)
end
-- 特殊召唤手续的解放素材过滤函数：检查是否为「花札卫-柳间小野道风-」以外的11星「花札卫」怪兽，且解放后能腾出怪兽区格子并满足控制者/表侧条件。
function c89818984.hspfilter(c,tp)
	return c:IsSetCard(0xe6) and c:IsLevel(11) and not c:IsCode(89818984)
		-- 检查解放该怪兽后己方怪兽区至少有1个空位，且目标为己方控制或处于表侧表示。
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 特殊召唤手续的发动条件函数：检查场上是否存在满足hspfilter条件的可解放怪兽。
function c89818984.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查己方玩家场上是否存在至少1只满足hspfilter条件的可用于特殊召唤解放的怪兽。
	return Duel.CheckReleaseGroupEx(tp,c89818984.hspfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 特殊召唤手续的目标选择函数：获取可解放的候选怪兽并让玩家选择1只暂存到LabelObject。
function c89818984.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取己方场上可因特殊召唤解放的怪兽组并按hspfilter筛选。
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c89818984.hspfilter,nil,tp)
	-- 向己方玩家发送选择提示信息：“请选择要解放的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续的处理函数：将选定的怪兽作为特殊召唤手续解放。
function c89818984.hspop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤原因解放选定的11星「花札卫」怪兽。
	Duel.Release(g,REASON_SPSUMMON)
end
-- ①效果的目标函数：必发效果始终可发动，设置己方抽1张卡的操作信息。
function c89818984.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为己方（tp）。
	Duel.SetTargetPlayer(tp)
	-- 将抽卡数量参数1写入当前连锁的对象参数。
	Duel.SetTargetParam(1)
	-- 设置己方抽1张卡的操作信息（CATEGORY_DRAW）。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果的处理函数：己方抽1张并给双方确认，中断效果后若是「花札卫」怪兽则可特殊召唤，否则送去墓地，最后洗切手卡。（注意：非花札卫分支的送墓调用缺少CATEGORY_TOGRAVE声明，详见第27条注释）
function c89818984.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p（己方）和抽卡数量d（1）。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 己方以效果原因抽1张卡，若实际抽卡成功则继续执行后续处理。
	if Duel.Draw(p,d,REASON_EFFECT)~=0 then
		-- 获取刚才抽到的那1张卡。
		local tc=Duel.GetOperatedGroup():GetFirst()
		-- 将抽到的卡片展示给对方确认。
		Duel.ConfirmCards(1-tp,tc)
		-- 中断当前效果处理时点，使确认后的特殊召唤或送去墓地与抽卡视为不同时处理。
		Duel.BreakEffect()
		if tc:IsType(TYPE_MONSTER) and tc:IsSetCard(0xe6) then
			if tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
				-- 检查己方怪兽区是否至少有1个空位用于特殊召唤。
				and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
				-- 询问己方玩家是否要将抽到的「花札卫」怪兽特殊召唤。
				and Duel.SelectYesNo(tp,aux.Stringid(89818984,1)) then  --"是否特殊召唤？"
				-- 将抽到的「花札卫」怪兽以表侧表示特殊召唤到己方场上。
				Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
			end
		else
			-- 【脚本缺陷/YGO402】抽到的卡不是「花札卫」怪兽时以效果原因将其送去墓地；但发动型效果e2的SetCategory仅写了CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON，遗漏了CATEGORY_TOGRAVE。影响：依赖Effect.IsHasCategory(CATEGORY_TOGRAVE)的分类判定无法识别该效果包含送墓处理。正确写法：将e2:SetCategory修改为e2:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)。
			Duel.SendtoGrave(tc,REASON_EFFECT)
		end
		-- 手动洗切己方手卡。
		Duel.ShuffleHand(tp)
	end
end
-- 自定义同调等级计算函数：将每只同调素材怪兽的等级统一视为2星。
function c89818984.cardiansynlevel(c)
	return 2
end
-- 同调素材过滤函数：检查卡片是否表侧表示（含灵摆/魔陷区表侧）、可作为目标同调怪兽的素材并满足额外过滤条件f。
function c89818984.synfilter(c,syncard,tuner,f)
	return c:IsFaceupEx() and c:IsCanBeSynchroMaterial(syncard,tuner) and (f==nil or f(c,syncard))
end
-- 递归回溯检查函数：将候选怪兽加入素材组g后判断是否达成同调召唤条件或能否继续添加素材。
function c89818984.syncheck(c,g,mg,tp,lv,syncard,minc,maxc)
	g:AddCard(c)
	local ct=g:GetCount()
	local res=c89818984.syngoal(g,tp,lv,syncard,minc,ct)
		or (ct<maxc and mg:IsExists(c89818984.syncheck,1,g,g,mg,tp,lv,syncard,minc,maxc))
	g:RemoveCard(c)
	return res
end
-- 同调完成条件判定函数：检查素材数量、额外怪兽区可用格子、常规等级和或全员当作2星的等级和，以及必须成为素材的限制。
function c89818984.syngoal(g,tp,lv,syncard,minc,ct)
	-- 检查当前素材数达到下限minc且将素材送墓后己方有足够位置从额外卡组召唤该同调怪兽。
	return ct>=minc and Duel.GetLocationCountFromEx(tp,tp,g,syncard)>0
		and (g:CheckWithSumEqual(Card.GetSynchroLevel,lv,ct,ct,syncard)
			or g:CheckWithSumEqual(c89818984.cardiansynlevel,lv,ct,ct,syncard))
		-- 检查当前素材组是否满足所有EFFECT_MUST_BE_SMATERIAL（必须作为同调素材）的限制效果。
		and aux.MustMaterialCheck(g,tp,EFFECT_MUST_BE_SMATERIAL)
end
-- 自定义同调素材的目标检查函数：判定能否以自身为调整、按原等级或全员2星方式同调召唤syncard。
function c89818984.syntg(e,syncard,f,min,max)
	local minc=min+1
	local maxc=max+1
	local c=e:GetHandler()
	local tp=syncard:GetControler()
	local lv=syncard:GetLevel()
	if lv<=c:GetLevel() and lv<=c89818984.cardiansynlevel(c) then return false end
	local g=Group.FromCards(c)
	-- 获取己方可用的同调素材并按synfilter条件筛选（排除自身c）。
	local mg=Duel.GetSynchroMaterial(tp):Filter(c89818984.synfilter,c,syncard,c,f)
	return mg:IsExists(c89818984.syncheck,1,g,g,mg,tp,lv,syncard,minc,maxc)
end
-- 自定义同调素材的选择处理函数：循环让玩家从满足递归条件的候选集中逐张选取同调素材并最终设置。
function c89818984.synop(e,tp,eg,ep,ev,re,r,rp,syncard,f,min,max)
	local minc=min+1
	local maxc=max+1
	local c=e:GetHandler()
	local lv=syncard:GetLevel()
	local g=Group.FromCards(c)
	-- 获取己方可用的同调素材并按synfilter条件筛选（排除自身c）。
	local mg=Duel.GetSynchroMaterial(tp):Filter(c89818984.synfilter,c,syncard,c,f)
	for i=1,maxc do
		local cg=mg:Filter(c89818984.syncheck,g,g,mg,tp,lv,syncard,minc,maxc)
		if cg:GetCount()==0 then break end
		local minct=1
		if c89818984.syngoal(g,tp,lv,syncard,minc,i) then
			minct=0
		end
		-- 向己方玩家发送选择提示信息：“请选择要作为同调素材的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SMATERIAL)  --"请选择要作为同调素材的卡"
		local sg=cg:Select(tp,minct,1,nil)
		if sg:GetCount()==0 then break end
		g:Merge(sg)
	end
	-- 将最终选定的卡片组g设置为本次同调召唤使用的素材。
	Duel.SetSynchroMaterial(g)
end
